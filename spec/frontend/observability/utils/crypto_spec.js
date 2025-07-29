/**
 * Test suite for cross-frame authentication encryption
 *
 * These tests validate the security implementation across both Vue and React
 * applications, ensuring encryption/decryption works correctly and securely.
 */

import {
  encryptPayload,
  decryptPayload,
  isCryptoSupported,
  generateSecureRandom,
  generateNonce,
} from '../../../../app/assets/javascripts/observability/utils/crypto';

describe('Cross-Frame Authentication Encryption', () => {
  const fixtures = {
    origin: 'https://test-origin.com',
    encryptionKey: 'test-encryption-key-for-unit-tests-only',
    payload: {
      userId: 'test-user-123',
      accessJwt: 'fake.jwt.token',
      refreshJwt: 'fake.refresh.jwt.refresh',
      theme: 'dark',
      nonce: 'test-nonce-123456789abcdef',
      timestamp: Date.now(),
      counter: 1,
    },
  };

  const testHelpers = {
    async setupCrypto() {
      if (!global.crypto) {
        const { webcrypto } = await import('crypto');
        global.crypto = webcrypto;
      }
      if (!global.crypto.subtle) {
        const { webcrypto } = await import('crypto');
        global.crypto.subtle = webcrypto.subtle;
      }
    },

    withoutCrypto(testFn) {
      const originalCrypto = global.crypto;
      const originalSubtle = global.crypto?.subtle;

      return () => {
        delete global.crypto;

        try {
          return testFn();
        } finally {
          global.crypto = originalCrypto;
          if (originalCrypto && originalSubtle) {
            global.crypto.subtle = originalSubtle;
          }
        }
      };
    },

    encryptWithFixtures(payload = fixtures.payload) {
      return encryptPayload(payload, fixtures.origin, fixtures.encryptionKey);
    },

    decryptWithFixtures(encrypted) {
      return decryptPayload(encrypted, fixtures.origin, fixtures.encryptionKey);
    },
  };

  beforeAll(testHelpers.setupCrypto);

  describe('Crypto Feature Detection', () => {
    it('detects crypto API support', () => {
      expect(isCryptoSupported()).toBe(true);
    });

    it(
      'handles missing crypto API gracefully',
      testHelpers.withoutCrypto(() => {
        expect(isCryptoSupported()).toBe(false);
      }),
    );

    it('generates nonce when crypto is supported', () => {
      const nonce = generateNonce();
      expect(nonce).toMatch(/^[a-f0-9]{32}$/);
    });

    it(
      'throws error when crypto is not supported',
      testHelpers.withoutCrypto(() => {
        expect(() => generateNonce()).toThrow('Crypto API not supported');
      }),
    );
  });

  describe('Encryption/Decryption Workflow', () => {
    it('encrypts and decrypts payload successfully', async () => {
      const encrypted = await testHelpers.encryptWithFixtures();
      expect(encrypted).toEqual(
        expect.objectContaining({
          encrypted: expect.any(Array),
          salt: expect.any(Array),
          iv: expect.any(Array),
          algorithm: 'AES-GCM',
          timestamp: expect.any(Number),
        }),
      );

      const decrypted = await testHelpers.decryptWithFixtures(encrypted);
      expect(decrypted).toEqual(fixtures.payload);
    });

    it('fails decryption with wrong origin', async () => {
      const encrypted = await testHelpers.encryptWithFixtures();

      await expect(
        decryptPayload(encrypted, 'https://wrong-origin.com', fixtures.encryptionKey),
      ).rejects.toThrow('Crypto operation failed');
    });

    it('fails decryption with tampered data', async () => {
      const encrypted = await testHelpers.encryptWithFixtures();
      encrypted.encrypted[0] = (encrypted.encrypted[0] + 1) % 256;

      await expect(testHelpers.decryptWithFixtures(encrypted)).rejects.toThrow(
        'Crypto operation failed',
      );
    });

    it('fails decryption with old timestamp', async () => {
      const encrypted = await testHelpers.encryptWithFixtures();
      encrypted.timestamp = Date.now() - 10 * 60 * 1000;

      await expect(testHelpers.decryptWithFixtures(encrypted)).rejects.toThrow(
        'Crypto operation failed',
      );
    });
  });

  describe('Security Validations', () => {
    it('generates unique nonces', () => {
      const nonce1 = generateSecureRandom(32);
      const nonce2 = generateSecureRandom(32);

      expect(nonce1).not.toBe(nonce2);
      expect(nonce1).toHaveLength(64);
      expect(nonce2).toHaveLength(64);
    });

    describe('generateSecureRandom validation', () => {
      const validInputs = [1, 32, 100, undefined];
      const invalidInputs = [
        [0, 'Length must be a positive integer'],
        [-1, 'Length must be a positive integer'],
        [1.5, 'Length must be a positive integer'],
        ['32', 'Length must be a positive integer'],
        [NaN, 'Length must be a positive integer'],
      ];

      validInputs.forEach((input) => {
        it(`accepts valid input: ${input}`, () => {
          expect(() => generateSecureRandom(input)).not.toThrow();
        });
      });

      invalidInputs.forEach(([input, expectedError]) => {
        it(`rejects invalid input: ${input}`, () => {
          expect(() => generateSecureRandom(input)).toThrow(expectedError);
        });
      });
    });

    const payloadTestCases = [
      {
        name: 'small payload',
        payload: { test: 'small' },
      },
      {
        name: 'large payload',
        payload: {
          test: 'large',
          data: 'x'.repeat(10000),
          nested: {
            deep: {
              structure: {
                with: ['arrays', 'and', 'objects'],
                numbers: [1, 2, 3, 4, 5],
              },
            },
          },
        },
      },
      {
        name: 'unicode payload',
        payload: {
          emoji: '🔐🛡️🔑',
          chinese: '加密数据',
          arabic: 'البيانات المشفرة',
          special: '!@#$%^&*()_+-=[]{}|;:,.<>?',
          quotes: '"\'`',
        },
      },
      {
        name: 'empty payload',
        payload: {},
      },
    ];

    payloadTestCases.forEach(({ name, payload }) => {
      it(`handles ${name}`, async () => {
        const encrypted = await testHelpers.encryptWithFixtures(payload);
        expect(encrypted).toEqual(
          expect.objectContaining({
            encrypted: expect.any(Array),
            salt: expect.any(Array),
            iv: expect.any(Array),
            algorithm: 'AES-GCM',
            timestamp: expect.any(Number),
          }),
        );

        const decrypted = await testHelpers.decryptWithFixtures(encrypted);
        expect(decrypted).toEqual(payload);
      });
    });
  });

  describe('Error Handling', () => {
    const errorTestCases = [
      {
        name: 'invalid algorithm',
        setup: (encrypted) => {
          const modified = { ...encrypted, algorithm: 'INVALID-ALGORITHM' };
          return modified;
        },
      },
      {
        name: 'malformed encrypted data',
        setup: (encrypted) => {
          const modified = { ...encrypted, encrypted: 'not-an-array' };
          return modified;
        },
      },
    ];

    errorTestCases.forEach(({ name, setup }) => {
      it(`handles ${name}`, async () => {
        const encrypted = await testHelpers.encryptWithFixtures();
        const modifiedEncrypted = setup(encrypted);

        await expect(testHelpers.decryptWithFixtures(modifiedEncrypted)).rejects.toThrow(
          'Crypto operation failed',
        );
      });
    });
  });

  describe('Performance Tests', () => {
    const PERFORMANCE_THRESHOLD_MS = 100;

    async function measureTime(operation) {
      const startTime = performance.now();
      await operation();
      return performance.now() - startTime;
    }

    it('encrypts and decrypts within reasonable time limits', async () => {
      const encryptionTime = await measureTime(() => testHelpers.encryptWithFixtures());

      const encrypted = await testHelpers.encryptWithFixtures();
      const decryptionTime = await measureTime(() => testHelpers.decryptWithFixtures(encrypted));

      expect(encryptionTime).toBeLessThan(PERFORMANCE_THRESHOLD_MS);
      expect(decryptionTime).toBeLessThan(PERFORMANCE_THRESHOLD_MS);
    });

    it('handles multiple concurrent operations', async () => {
      const operations = Array.from({ length: 10 }, async (_, i) => {
        const payload = { ...fixtures.payload, counter: i };
        const encrypted = await testHelpers.encryptWithFixtures(payload);
        return testHelpers.decryptWithFixtures(encrypted);
      });

      const results = await Promise.all(operations);

      results.forEach((result, index) => {
        expect(result.counter).toBe(index);
      });
    });
  });

  describe('Cross-Application Integration', () => {
    it('simulates full message flow between Vue and React', async () => {
      const vueMessage = {
        type: 'O11Y_JWT_LOGIN_ENCRYPTED',
        payload: await testHelpers.encryptWithFixtures(),
        encrypted: true,
      };

      expect(vueMessage).toEqual(
        expect.objectContaining({
          encrypted: true,
          type: 'O11Y_JWT_LOGIN_ENCRYPTED',
          payload: expect.any(Object),
        }),
      );

      const decryptedInReact = await testHelpers.decryptWithFixtures(vueMessage.payload);
      expect(decryptedInReact).toEqual(fixtures.payload);

      const reactResponse = {
        type: 'O11Y_AUTH_STATUS',
        authenticated: true,
        timestamp: Date.now(),
        nonce: fixtures.payload.nonce,
        counter: fixtures.payload.counter,
      };

      expect(reactResponse).toEqual(
        expect.objectContaining({
          authenticated: true,
          nonce: fixtures.payload.nonce,
          counter: fixtures.payload.counter,
        }),
      );
    });
  });
});
