import { createExecutionContext, waitOnExecutionContext } from 'cloudflare:test';
import { env } from 'cloudflare:workers';
import { describe, expect, it, vi } from 'vitest';

import { isAllowedAppRedirect, safeReturnTo } from '../src/auth/redirects';
import { pkceChallenge, randomToken } from '../src/lib/crypto';
import { setOidcSleep } from '../src/auth/oidc';
import worker from '../src/index';
import { appLogin, call, cookieValue, fakeIdp, flakyIdp, idpCalls, json, login, providersState } from './helpers';

describe('đích quay về', () => {
  it('chỉ nhận scheme app và vòng lặp 127.0.0.1 khớp tuyệt đối', () => {
    expect(isAllowedAppRedirect('com.tsudev.qulythuchi:/auth/callback')).toBe(true);
    expect(isAllowedAppRedirect('http://127.0.0.1:53111/callback')).toBe(true);
    for (const bad of [
      'http://localhost:53111/callback',
      'http://127.0.0.1:53111/callback/x',
      'http://127.0.0.1:80/callback',
      'https://evil.example/callback',
      'com.tsudev.qulythuchi:/auth/callback?x=1',
      'com.tsudev.qulythuchi.evil:/auth/callback',
      'http://127.0.0.1.evil.example:53111/callback',
    ]) {
      expect(isAllowedAppRedirect(bad), bad).toBe(false);
    }
  });

  it('return_to chỉ là đường dẫn tương đối cùng gốc', () => {
    expect(safeReturnTo('/app/bao-cao')).toBe('/app/bao-cao');
    for (const bad of ['//evil.example', 'https://evil.example', '/\\evil', 'javascript:alert(1)', '/a\r\nb', undefined]) {
      expect(safeReturnTo(bad)).toBe('/app/');
    }
  });
});

describe('đăng nhập app (PKCE + mã một lần)', () => {
  it('đi trọn luồng, cấp token, gọi được /me', async () => {
    const idp = await fakeIdp();
    const r = await appLogin(idp);
    expect(r.start.status).toBe(302);
    expect(r.authorize.searchParams.get('code_challenge_method')).toBe('S256');
    expect(r.authorize.searchParams.get('client_id')).toBe('qulythuchi');
    expect(r.authorize.searchParams.get('redirect_uri')).toBe('https://qulythuchi.tsudev.com/auth/callback');
    expect(r.back.searchParams.get('state')).toBe(r.appState);
    expect(r.token.status).toBe(200);
    expect(r.body.refresh_token).toMatch(/^qtr_/);
    expect(r.body.expires_in).toBe(900);
    const me = await call('/api/v1/me', { headers: { Authorization: `Bearer ${r.body.access_token}` } });
    expect(me.status).toBe(200);
    const body: any = await me.json();
    expect(body.display_name).toBe('Người Dùng');
    expect(body.status).toBe('active');
    expect(body.device_id).toBe(r.body.device_id);
  });

  it('từ chối redirect_uri ngoài danh sách mà KHÔNG chuyển hướng', async () => {
    await fakeIdp();
    const res = await call(
      '/auth/app/start?redirect_uri=https%3A%2F%2Fevil.example%2Fcb&state=aaaaaaaaaaaaaaaaaaaa&code_challenge=' +
        'a'.repeat(43) +
        '&code_challenge_method=S256',
    );
    expect(res.status).toBe(400);
    expect(res.headers.get('Location')).toBeNull();
  });

  it('callback thiếu cookie gắn trình duyệt bị chặn (chống CSRF đăng nhập)', async () => {
    await fakeIdp();
    const start = await call('/auth/web/start');
    const state = new URL(start.headers.get('Location')!).searchParams.get('state');
    const res = await call(`/auth/callback?code=idp-code&state=${state}`);
    expect(res.status).toBe(400);
  });

  it('state sai bị từ chối; state chỉ dùng được một lần', async () => {
    await fakeIdp();
    const start = await call('/auth/web/start');
    const binder = cookieValue(start, '__Host-qt_login')!;
    const state = new URL(start.headers.get('Location')!).searchParams.get('state')!;
    const wrong = await call('/auth/callback?code=idp-code&state=khong-dung', { headers: { Cookie: `__Host-qt_login=${binder}` } });
    expect(wrong.status).toBe(400);
    const ok = await call(`/auth/callback?code=idp-code&state=${state}`, { headers: { Cookie: `__Host-qt_login=${binder}` } });
    expect(ok.status).toBe(401); // idp.nonce chưa đặt ⇒ id_token sai nonce
    const again = await call(`/auth/callback?code=idp-code&state=${state}`, { headers: { Cookie: `__Host-qt_login=${binder}` } });
    expect(again.status).toBe(400);
  });

  it('id_token sai nonce hoặc sai audience bị từ chối', async () => {
    for (const opt of [{ tamperNonce: true }, { wrongAud: true }]) {
      const idp = await fakeIdp(opt);
      const r = await appLogin(idp);
      expect(r.cb.status).toBe(401);
    }
  });

  it('mã một lần không dùng lại được và đòi đúng code_verifier', async () => {
    const idp = await fakeIdp();
    const r = await appLogin(idp);
    const reuse = await call(
      '/api/v1/auth/token',
      json({
        grant_type: 'authorization_code',
        code: r.back.searchParams.get('code'),
        code_verifier: r.verifier,
        redirect_uri: 'http://127.0.0.1:53111/callback',
        device_name: 'x',
        platform: 'linux',
      }),
    );
    expect(reuse.status).toBe(400);

    // Lượt mới: lấy mã mới rồi đổi bằng verifier SAI (kẻ chặn được mã nhưng không có verifier).
    const verifier = randomToken(48);
    const start = await call(
      `/auth/app/start?${new URLSearchParams({
        redirect_uri: 'com.tsudev.qulythuchi:/auth/callback',
        state: randomToken(20),
        code_challenge: await pkceChallenge(verifier),
        code_challenge_method: 'S256',
      }).toString()}`,
    );
    const authorize = new URL(start.headers.get('Location')!);
    idp.nonce = authorize.searchParams.get('nonce')!;
    const cb = await call(`/auth/callback?code=idp-code&state=${authorize.searchParams.get('state')}`, {
      headers: { Cookie: `__Host-qt_login=${cookieValue(start, '__Host-qt_login')}` },
    });
    const back = new URL(cb.headers.get('Location')!);
    expect(back.protocol).toBe('com.tsudev.qulythuchi:');
    const bad = await call(
      '/api/v1/auth/token',
      json({
        grant_type: 'authorization_code',
        code: back.searchParams.get('code'),
        code_verifier: randomToken(48),
        redirect_uri: 'com.tsudev.qulythuchi:/auth/callback',
        device_name: 'x',
        platform: 'android',
      }),
    );
    expect(bad.status).toBe(400);
  });

  it('gợi ý lối Google/Apple/GitHub chuyển thành idp_hint; giá trị lạ bị chặn/bỏ', async () => {
    const q = async (provider: string) =>
      call(
        `/auth/app/start?${new URLSearchParams({
          redirect_uri: 'com.tsudev.qulythuchi:/auth/callback',
          state: randomToken(20),
          code_challenge: await pkceChallenge(randomToken(48)),
          code_challenge_method: 'S256',
          provider,
        }).toString()}`,
      );
    const g = await q('google');
    expect(g.status).toBe(302);
    expect(new URL(g.headers.get('Location')!).searchParams.get('idp_hint')).toBe('google');
    const apple = await q('apple');
    expect(apple.status).toBe(302);
    expect(new URL(apple.headers.get('Location')!).searchParams.get('idp_hint')).toBe('apple');
    const fb = await q('facebook');
    expect(fb.status).toBe(400);
    const web = await call('/auth/web/start?return_to=/app/&provider=evil');
    expect(web.status).toBe(302);
    expect(new URL(web.headers.get('Location')!).searchParams.has('idp_hint')).toBe(false);
    const gh = await call('/auth/web/start?return_to=/app/&provider=github');
    expect(new URL(gh.headers.get('Location')!).searchParams.get('idp_hint')).toBe('github');
  });

  it('refresh xoay vòng; dùng lại token cũ ⇒ thu hồi cả thiết bị', async () => {
    const { body, auth } = await login();
    const first = await call('/api/v1/auth/token', json({ grant_type: 'refresh_token', refresh_token: body.refresh_token }));
    expect(first.status).toBe(200);
    const rotated: any = await first.json();
    expect(rotated.refresh_token).not.toBe(body.refresh_token);
    const replay = await call('/api/v1/auth/token', json({ grant_type: 'refresh_token', refresh_token: body.refresh_token }));
    expect(replay.status).toBe(401);
    // Cả token mới lẫn access token cũ đều mất hiệu lực.
    const next = await call('/api/v1/auth/token', json({ grant_type: 'refresh_token', refresh_token: rotated.refresh_token }));
    expect(next.status).toBe(401);
    expect((await call('/api/v1/me', { headers: auth })).status).toBe(401);
    const events = await env.DB.prepare("SELECT COUNT(*) AS n FROM audit_log WHERE event = 'refresh_reuse_revoked'").first<{ n: number }>();
    expect(events!.n).toBeGreaterThan(0);
  });

  it('đăng xuất thu hồi thiết bị', async () => {
    const { body, auth } = await login();
    expect((await call('/api/v1/auth/logout', json({ refresh_token: body.refresh_token }))).status).toBe(204);
    expect((await call('/api/v1/me', { headers: auth })).status).toBe(401);
  });

  it('access token giả mạo hoặc thiếu ⇒ 401', async () => {
    const { body } = await login();
    const parts = String(body.access_token).split('.');
    const forged = `${parts[0]}.${btoa(JSON.stringify({ sub: 'other', did: 'x' })).replace(/=+$/, '')}.${parts[2]}`;
    expect((await call('/api/v1/me', { headers: { Authorization: `Bearer ${forged}` } })).status).toBe(401);
    expect((await call('/api/v1/me')).status).toBe(401);
    expect((await call('/api/v1/sync/pull')).status).toBe(401);
  });
});

describe('đăng nhập web (cookie)', () => {
  async function webLogin() {
    const idp = await fakeIdp();
    const start = await call('/auth/web/start?return_to=%2Fapp%2Fbao-cao');
    const authorize = new URL(start.headers.get('Location')!);
    idp.nonce = authorize.searchParams.get('nonce')!;
    const binder = cookieValue(start, '__Host-qt_login')!;
    const cb = await call(`/auth/callback?code=idp-code&state=${authorize.searchParams.get('state')}`, {
      headers: { Cookie: `__Host-qt_login=${binder}` },
    });
    return { cb, session: cookieValue(cb, '__Host-qt_session')! };
  }

  it('đặt cookie __Host- HttpOnly Secure SameSite=Strict và quay về return_to', async () => {
    const { cb, session } = await webLogin();
    expect(cb.status).toBe(302);
    expect(cb.headers.get('Location')).toBe('/app/bao-cao');
    const set = cb.headers.getSetCookie().find((c) => c.startsWith('__Host-qt_session='))!;
    expect(set).toMatch(/HttpOnly/);
    expect(set).toMatch(/Secure/);
    expect(set).toMatch(/SameSite=Strict/);
    expect(set).toMatch(/Path=\//);
    const status: any = await (await call('/api/v1/auth/status', { headers: { Cookie: `__Host-qt_session=${session}` } })).json();
    expect(status.signed_in).toBe(true);
  });

  it('ghi bằng cookie đòi Origin đúng + header CSRF', async () => {
    const { session } = await webLogin();
    const cookie = `__Host-qt_session=${session}`;
    const body = { records: [] };
    const noCsrf = await call('/api/v1/sync/push', json(body, { Cookie: cookie }));
    expect(noCsrf.status).toBe(403);
    const evil = await call('/api/v1/sync/push', json(body, { Cookie: cookie, Origin: 'https://evil.example', 'X-Qt-Csrf': '1' }));
    expect(evil.status).toBe(403);
    const ok = await call('/api/v1/sync/push', json(body, { Cookie: cookie, Origin: 'https://qulythuchi.tsudev.com', 'X-Qt-Csrf': '1' }));
    expect(ok.status).toBe(400); // qua CSRF, rơi vào kiểm gói rỗng
    expect((await call('/api/v1/me', { headers: { Cookie: cookie } })).status).toBe(200);
  });

  it('đăng xuất web thu hồi phiên', async () => {
    const { session } = await webLogin();
    const cookie = `__Host-qt_session=${session}`;
    const out = await call('/api/v1/auth/web-logout', {
      method: 'POST',
      headers: { Cookie: cookie, Origin: 'https://qulythuchi.tsudev.com', 'X-Qt-Csrf': '1' },
    });
    expect(out.status).toBe(204);
    expect((await call('/api/v1/me', { headers: { Cookie: cookie } })).status).toBe(401);
  });
});

describe('giới hạn tần suất', () => {
  it('đăng nhập dồn dập từ một IP bị chặn 429', async () => {
    await fakeIdp();
    let last = 0;
    for (let i = 0; i < 32; i++) {
      last = (await call('/auth/web/start', { headers: { 'CF-Connecting-IP': '203.0.113.9' } })).status;
    }
    expect(last).toBe(429);
  });
});

describe('GET /api/v1/auth/providers (AUTH_AND_ACCOUNT mục 3.2)', () => {
  type Body = { providers: { id: string; name: string }[]; source: string };
  const get = async () => {
    const res = await call('/api/v1/auth/providers');
    expect(res.status).toBe(200);
    return res.json<Body>();
  };

  it('lấy từ IdP, giữ thứ tự Google/Apple/GitHub, bỏ lối lạ, đệm 5 phút', async () => {
    await fakeIdp();
    providersState.status = 200;
    providersState.calls = 0;
    providersState.body = {
      providers: [
        { id: 'github', name: 'GitHub', idp_hint: 'github' },
        { id: 'facebook', name: 'Facebook', idp_hint: 'facebook' },
        { id: 'apple', name: 'Apple', idp_hint: 'apple' },
        { id: 'google', name: 'Google', idp_hint: 'google' },
      ],
    };
    const res = await call('/api/v1/auth/providers');
    expect(res.headers.get('Cache-Control')).toContain('max-age=300');
    const body = await res.json<Body>();
    expect(body).toEqual({
      providers: [
        { id: 'google', name: 'Google' },
        { id: 'apple', name: 'Apple' },
        { id: 'github', name: 'GitHub' },
      ],
      source: 'idp',
    });
    await get();
    expect(providersState.calls).toBe(1);
  });

  it('IdP chưa bật Apple ⇒ không có Apple; IdP tắt hết lối liên kết ⇒ danh sách rỗng', async () => {
    await fakeIdp();
    providersState.status = 200;
    providersState.body = { providers: [{ id: 'google', name: 'Google', idp_hint: 'google' }] };
    expect((await get()).providers.map((p) => p.id)).toEqual(['google']);
    await fakeIdp();
    providersState.body = { providers: [] };
    expect(await get()).toEqual({ providers: [], source: 'idp' });
  });

  it('IdP lỗi/chưa có endpoint ⇒ dự phòng Google + GitHub, KHÔNG BAO GIỜ Apple', async () => {
    for (const [status, body] of [
      [404, { error: 'not_found' }],
      [200, { providers: 'apple' }],
    ] as const) {
      await fakeIdp();
      providersState.status = status;
      providersState.body = body;
      expect(await get()).toEqual({
        providers: [
          { id: 'google', name: 'Google' },
          { id: 'github', name: 'GitHub' },
        ],
        source: 'fallback',
      });
    }
    providersState.status = 200;
  });
});

describe('IdP chập chờn (lớp Cloudflare trước tsudev trả 429/503)', () => {
  const IDP = 'https://idp.test/oidc';
  setOidcSleep(() => Promise.resolve());

  it('discovery 429 hai lần rồi 200 ⇒ vẫn bắt đầu đăng nhập được', async () => {
    const idp = await fakeIdp();
    flakyIdp.set(`${IDP}/.well-known/openid-configuration`, [429, 503]);
    const { start, body } = await appLogin(idp);
    expect(start.status).toBe(302);
    expect(body.access_token).toBeTruthy();
    flakyIdp.clear();
  });

  it('discovery/JWKS hết hạn đệm mà IdP lỗi ⇒ dùng bản cũ ≤ 24 giờ; quá 24 giờ ⇒ 502', async () => {
    const idp = await fakeIdp();
    expect((await appLogin(idp)).body.access_token).toBeTruthy();
    const now = Date.now();
    const spy = vi.spyOn(Date, 'now').mockReturnValue(now + 2 * 60 * 60 * 1000);
    try {
      flakyIdp.set(`${IDP}/.well-known/openid-configuration`, Array<number>(30).fill(503));
      flakyIdp.set(`${IDP}/jwks`, Array<number>(30).fill(503));
      expect((await appLogin(idp)).body.access_token).toBeTruthy();
      spy.mockReturnValue(now + 25 * 60 * 60 * 1000);
      const late = await call('/auth/web/start?return_to=/app/');
      expect(late.status).toBe(502);
      expect((await late.json<{ code: string }>()).code).toBe('idp_unavailable');
    } finally {
      spy.mockRestore();
      flakyIdp.clear();
    }
  });

  it('đổi mã: 429 ⇒ thử lại (chưa tới IdP); 503 ⇒ KHÔNG thử lại (mã có thể đã tiêu), báo idp_unavailable', async () => {
    let idp = await fakeIdp();
    flakyIdp.set(`${IDP}/token`, [429]);
    expect((await appLogin(idp)).body.access_token).toBeTruthy();

    idp = await fakeIdp();
    flakyIdp.set(`${IDP}/token`, [503]);
    idpCalls.length = 0;
    const r = await appLogin(idp);
    expect(r.body.access_token).toBeUndefined();
    expect(idpCalls.filter((u) => u === `${IDP}/token`).length).toBe(1);
    flakyIdp.clear();
  });
});

describe('host phụ qulythuchi.tsumind.com (TMD1)', () => {
  it('/auth/* ở host phụ ⇒ 302 sang gốc chuẩn, giữ đường + truy vấn, không đặt cookie', async () => {
    const ctx = createExecutionContext();
    const res = await worker.fetch(
      new Request('https://qulythuchi.tsumind.com/auth/web/start?return_to=%2Fapp%2Fbao-cao', { redirect: 'manual' }),
      env,
      ctx,
    );
    await waitOnExecutionContext(ctx);
    expect(res.status).toBe(302);
    expect(res.headers.get('Location')).toBe('https://qulythuchi.tsudev.com/auth/web/start?return_to=%2Fapp%2Fbao-cao');
    expect(res.headers.getSetCookie()).toEqual([]);
  });

  it('/auth/* ở gốc chuẩn vẫn bắt đầu đăng nhập như cũ; /api/* ở host phụ không bị chuyển', async () => {
    await fakeIdp();
    const start = await call('/auth/web/start');
    expect(start.status).toBe(302);
    expect(start.headers.get('Location')).not.toMatch(/^https:\/\/qulythuchi\.tsudev\.com\/auth\//);
    const ctx = createExecutionContext();
    const health = await worker.fetch(new Request('https://qulythuchi.tsumind.com/api/v1/health'), env, ctx);
    await waitOnExecutionContext(ctx);
    expect(health.status).toBe(200);
  });
});
