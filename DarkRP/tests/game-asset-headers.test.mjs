import assert from 'node:assert/strict';
import test from 'node:test';
import { gameAssetCacheHeadersPlugin } from '../vite-asset-headers.mjs';

test('caches versioned browser game archives immutably', () => {
  let middleware;
  gameAssetCacheHeadersPlugin().configureServer({
    middlewares: {
      use: (handler) => {
        middleware = handler;
      },
    },
  });

  const headers = new Map();
  let nextCalled = false;
  middleware(
    { url: '/game/valve.pk3?v=xash3drp-half-life-assets-v1' },
    { setHeader: (name, value) => headers.set(name, value) },
    () => {
      nextCalled = true;
    },
  );

  assert.equal(headers.get('Cache-Control'), 'public, max-age=31536000, immutable');
  assert.equal(headers.get('Accept-Ranges'), 'bytes');
  assert.equal(nextCalled, true);
});
