import assert from 'node:assert/strict';
import test from 'node:test';
import {
  launchOptionsFor,
  parseBridgeAddress,
} from '../src/services/ts-server-list.ts';

test('parses the forwarded WebSocket bridge host and port', () => {
  assert.equal(
    parseBridgeAddress(
      'wss://stunning-memory-5173-27017.app.github.dev/ws',
      'https:',
    ),
    'stunning-memory-5173-27017.app.github.dev:443',
  );
});

test('rejects an insecure bridge from an HTTPS page', () => {
  assert.throws(
    () => parseBridgeAddress('ws://bridge.example.test:27017/ws', 'https:'),
    /requires a secure wss:\/\/ bridge URL/,
  );
});

test('rejects bridge paths the UDP relay does not serve', () => {
  assert.throws(
    () => parseBridgeAddress('wss://bridge.example.test/socket', 'https:'),
    /must use ws\(s\):\/\/host/,
  );
});

test('joins the TS server using the browser DarkRP game and explicit bridge', () => {
  const previousLocation = globalThis.location;
  Object.defineProperty(globalThis, 'location', {
    configurable: true,
    value: {
      protocol: 'https:',
      search: '?bridge=wss://codespace-27017.app.github.dev/ws&tsclient=1',
    },
  });

  try {
    assert.equal(
      launchOptionsFor({
        address: '127.0.0.1',
        port: 27015,
        maxPlayers: 8,
      }),
      '-game dmrp +connect 127.0.0.1:27015 +maxplayers 8 +bridge codespace-27017.app.github.dev:443',
    );
  } finally {
    if (previousLocation === undefined) {
      delete globalThis.location;
    } else {
      Object.defineProperty(globalThis, 'location', {
        configurable: true,
        value: previousLocation,
      });
    }
  }
});
