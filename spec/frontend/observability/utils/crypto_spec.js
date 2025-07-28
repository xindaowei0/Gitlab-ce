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
} from '../../../../app/assets/javascripts/observability/utils/crypto';

describe('Cross-Frame Authentication Encryption', () => {
  const testOrigin = 'https://test-origin.com';
  const testEncryptionKey = 'test-encryption-key-for-unit-tests-only';
  const testPayload = {
    userId: 'test-user-123',
    accessJwt: 'fake.jwt.token',
    refreshJwt: 'fake.refresh.jwt.refresh',
    theme: 'dark',
    nonce: 'test-nonce-123456789abcdef',
    timestamp: Date.now(),
    counter: 1,
  };

  beforeAll(async () => {
    if (!global.crypto) {
      const { webcrypto } = await import('crypto');
      global.crypto = webcrypto;
    }

    if (!global.crypto.subtle) {
      const { webcrypto } = await import('crypto');
      global.crypto.subtle = webcrypto.subtle;
    }
  });

  describe('Crypto Feature Detection', () => {
    it('should detect crypto API support', () => {
      expect(isCryptoSupported()).toBe(true);
    });

    it('should handle missing crypto API gracefully', () => {
      const originalCrypto = global.crypto;
      const originalSubtle = global.crypto?.subtle;

      delete global.crypto;

      expect(isCryptoSupported()).toBe(false);

      global.crypto = originalCrypto;
      if (originalCrypto && originalSubtle) {
        global.crypto.subtle = originalSubtle;
      }
    });
  });

  describe('Encryption/Decryption Workflow', () => {
    it('should encrypt and decrypt payload successfully', async () => {
      const encrypted = await encryptPayload(testPayload, testOrigin, testEncryptionKey);

      expect(encrypted).toHaveProperty('encrypted');
      expect(encrypted).toHaveProperty('salt');
      expect(encrypted).toHaveProperty('iv');
      expect(encrypted).toHaveProperty('algorithm');
      expect(encrypted).toHaveProperty('timestamp');

      expect(Array.isArray(encrypted.encrypted)).toBe(true);
      expect(Array.isArray(encrypted.salt)).toBe(true);
      expect(Array.isArray(encrypted.iv)).toBe(true);
      expect(encrypted.algorithm).toBe('AES-GCM');

      const decrypted = await decryptPayload(encrypted, testOrigin, testEncryptionKey);
      expect(decrypted).toEqual(testPayload);
    });

    it('should fail decryption with wrong origin', async () => {
      const encrypted = await encryptPayload(testPayload, testOrigin, testEncryptionKey);

      await expect(
        decryptPayload(encrypted, 'https://wrong-origin.com', testEncryptionKey),
      ).rejects.toThrow('Crypto operation failed');
    });

    it('should fail decryption with tampered data', async () => {
      const encrypted = await encryptPayload(testPayload, testOrigin, testEncryptionKey);

      encrypted.encrypted[0] = (encrypted.encrypted[0] + 1) % 256;

      await expect(decryptPayload(encrypted, testOrigin, testEncryptionKey)).rejects.toThrow(
        'Crypto operation failed',
      );
    });

    it('should fail decryption with old timestamp', async () => {
      const encrypted = await encryptPayload(testPayload, testOrigin, testEncryptionKey);

      encrypted.timestamp = Date.now() - 10 * 60 * 1000;

      await expect(decryptPayload(encrypted, testOrigin, testEncryptionKey)).rejects.toThrow(
        'Crypto operation failed',
      );
    });
  });

  describe('Security Validations', () => {
    it('should generate unique nonces', () => {
      const nonce1 = generateSecureRandom(32);
      const nonce2 = generateSecureRandom(32);

      expect(nonce1).not.toBe(nonce2);
      expect(nonce1).toHaveLength(64);
      expect(nonce2).toHaveLength(64);
    });

    it('should handle different payload sizes', async () => {
      const smallPayload = { test: 'small' };
      const largePayload = {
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
      };

      const encryptedSmall = await encryptPayload(smallPayload, testOrigin, testEncryptionKey);
      const encryptedLarge = await encryptPayload(largePayload, testOrigin, testEncryptionKey);

      const decryptedSmall = await decryptPayload(encryptedSmall, testOrigin, testEncryptionKey);
      const decryptedLarge = await decryptPayload(encryptedLarge, testOrigin, testEncryptionKey);

      expect(decryptedSmall).toEqual(smallPayload);
      expect(decryptedLarge).toEqual(largePayload);
    });

    it('should handle special characters and unicode', async () => {
      const unicodePayload = {
        emoji: '🔐🛡️🔑',
        chinese: '加密数据',
        arabic: 'البيانات المشفرة',
        special: '!@#$%^&*()_+-=[]{}|;:,.<>?',
        quotes: '"\'`',
      };

      const encrypted = await encryptPayload(unicodePayload, testOrigin, testEncryptionKey);
      const decrypted = await decryptPayload(encrypted, testOrigin, testEncryptionKey);

      expect(decrypted).toEqual(unicodePayload);
    });
  });

  describe('Error Handling', () => {
    it('should handle invalid algorithm gracefully', async () => {
      const encrypted = await encryptPayload(testPayload, testOrigin, testEncryptionKey);
      encrypted.algorithm = 'INVALID-ALGORITHM';

      await expect(decryptPayload(encrypted, testOrigin, testEncryptionKey)).rejects.toThrow(
        'Crypto operation failed',
      );
    });

    it('should handle malformed encrypted payload', async () => {
      const malformedPayload = {
        encrypted: 'not-an-array',
        salt: [],
        iv: [],
        algorithm: 'AES-GCM',
        timestamp: Date.now(),
      };

      await expect(decryptPayload(malformedPayload, testOrigin, testEncryptionKey)).rejects.toThrow(
        'Crypto operation failed',
      );
    });

    it('should handle empty payloads', async () => {
      const emptyPayload = {};

      const encrypted = await encryptPayload(emptyPayload, testOrigin, testEncryptionKey);
      const decrypted = await decryptPayload(encrypted, testOrigin, testEncryptionKey);

      expect(decrypted).toEqual(emptyPayload);
    });
  });

  describe('Performance Tests', () => {
    it('should encrypt/decrypt within reasonable time limits', async () => {
      const startTime = performance.now();

      const encrypted = await encryptPayload(testPayload, testOrigin, testEncryptionKey);
      const encryptionTime = performance.now() - startTime;

      const decryptionStart = performance.now();
      await decryptPayload(encrypted, testOrigin, testEncryptionKey);
      const decryptionTime = performance.now() - decryptionStart;

      expect(encryptionTime).toBeLessThan(100);
      expect(decryptionTime).toBeLessThan(100);
    });

    it('should handle multiple concurrent operations', async () => {
      const operations = Array.from({ length: 10 }, async (_, i) => {
        const payload = { ...testPayload, counter: i };
        const encrypted = await encryptPayload(payload, testOrigin, testEncryptionKey);
        return decryptPayload(encrypted, testOrigin, testEncryptionKey);
      });

      const results = await Promise.all(operations);

      results.forEach((result, index) => {
        expect(result.counter).toBe(index);
      });
    });
  });

  describe('Cross-Application Integration', () => {
    it('should simulate full message flow', async () => {
      const vueMessage = {
        type: 'O11Y_JWT_LOGIN_ENCRYPTED',
        payload: await encryptPayload(testPayload, testOrigin, testEncryptionKey),
        encrypted: true,
      };

      expect(vueMessage.encrypted).toBe(true);
      expect(vueMessage.type).toBe('O11Y_JWT_LOGIN_ENCRYPTED');

      const decryptedInReact = await decryptPayload(
        vueMessage.payload,
        testOrigin,
        testEncryptionKey,
      );
      expect(decryptedInReact).toEqual(testPayload);

      const reactResponse = {
        type: 'O11Y_AUTH_STATUS',
        authenticated: true,
        timestamp: Date.now(),
        nonce: testPayload.nonce,
        counter: testPayload.counter,
      };

      expect(reactResponse.authenticated).toBe(true);
      expect(reactResponse.nonce).toBe(testPayload.nonce);
    });
  });
});
