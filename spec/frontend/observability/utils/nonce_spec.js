/**
 * Test suite for nonce generation utilities
 *
 * These tests validate the secure random generation and nonce creation
 * functionality used in observability features.
 */

import { webcrypto } from 'crypto';

import {
  generateSecureRandom,
  generateNonce,
} from '../../../../app/assets/javascripts/observability/utils/nonce';

describe('Nonce Generation Utilities', () => {
  const testHelpers = {
    setupCrypto() {
      if (!global.crypto) {
        global.crypto = webcrypto;
      }
      if (!global.crypto.getRandomValues) {
        global.crypto.getRandomValues = (array) => {
          const result = new Uint8Array(array.length);
          for (let i = 0; i < array.length; i += 1) {
            result[i] = i % 256;
          }
          array.set(result);
          return array;
        };
      }
    },

    withoutCrypto(testFn) {
      const originalCrypto = global.crypto;
      const originalGetRandomValues = global.crypto?.getRandomValues;

      return () => {
        delete global.crypto;

        try {
          return testFn();
        } finally {
          global.crypto = originalCrypto;
          if (originalCrypto && originalGetRandomValues) {
            global.crypto.getRandomValues = originalGetRandomValues;
          }
        }
      };
    },

    mockGetRandomValues(values) {
      const originalGetRandomValues = global.crypto.getRandomValues;
      global.crypto.getRandomValues = (array) => {
        const result = new Uint8Array(array.length);
        for (let i = 0; i < array.length; i += 1) {
          result[i] = values[i % values.length];
        }
        array.set(result);
        return array;
      };
      return () => {
        global.crypto.getRandomValues = originalGetRandomValues;
      };
    },
  };

  beforeAll(testHelpers.setupCrypto);

  describe('generateSecureRandom', () => {
    it('generates a hex string of the specified length', () => {
      const result = generateSecureRandom(16);
      expect(result).toMatch(/^[a-f0-9]{32}$/);
    });

    it('uses default length of 32 when no length is provided', () => {
      const result = generateSecureRandom();
      expect(result).toMatch(/^[a-f0-9]{64}$/);
    });

    it('generates different values on each call', () => {
      const result1 = generateSecureRandom(8);
      const result2 = generateSecureRandom(8);
      expect(result1).not.toBe(result2);
    });

    it('generates values with correct hex format', () => {
      const result = generateSecureRandom(4);
      expect(result).toMatch(/^[a-f0-9]{8}$/);
      expect(parseInt(result, 16)).not.toBeNaN();
    });

    it('throws error for non-positive length', () => {
      expect(() => generateSecureRandom(0)).toThrow('Length must be a positive integer');
      expect(() => generateSecureRandom(-1)).toThrow('Length must be a positive integer');
    });

    it('throws error for non-integer length', () => {
      expect(() => generateSecureRandom(3.5)).toThrow('Length must be a positive integer');
      expect(() => generateSecureRandom('16')).toThrow('Length must be a positive integer');
      expect(() => generateSecureRandom(null)).toThrow('Length must be a positive integer');
    });

    it('uses default length when undefined is passed', () => {
      const result = generateSecureRandom(undefined);
      expect(result).toMatch(/^[a-f0-9]{64}$/);
    });

    it('handles various valid lengths', () => {
      expect(() => generateSecureRandom(1)).not.toThrow();
      expect(() => generateSecureRandom(100)).not.toThrow();
      expect(() => generateSecureRandom(1000)).not.toThrow();
    });

    it('produces correct output length for different input lengths', () => {
      expect(generateSecureRandom(1)).toHaveLength(2);
      expect(generateSecureRandom(8)).toHaveLength(16);
      expect(generateSecureRandom(16)).toHaveLength(32);
      expect(generateSecureRandom(32)).toHaveLength(64);
    });

    it('throws error when crypto API is not available', () => {
      const testFn = testHelpers.withoutCrypto(() => {
        expect(() => generateSecureRandom(16)).toThrow('Crypto API not available');
      });
      testFn();
    });

    it('throws error when crypto exists but getRandomValues is missing', () => {
      const originalCrypto = global.crypto;
      const originalGetRandomValues = global.crypto?.getRandomValues;

      try {
        // Mock crypto without getRandomValues
        global.crypto = {};

        expect(() => generateSecureRandom(16)).toThrow('Crypto API not available');
      } finally {
        global.crypto = originalCrypto;
        if (originalCrypto && originalGetRandomValues) {
          global.crypto.getRandomValues = originalGetRandomValues;
        }
      }
    });

    it('throws error when crypto is null', () => {
      const originalCrypto = global.crypto;

      try {
        global.crypto = null;

        expect(() => generateSecureRandom(16)).toThrow('Crypto API not available');
      } finally {
        global.crypto = originalCrypto;
      }
    });
  });

  describe('generateNonce', () => {
    it('generates a nonce with correct length', () => {
      const nonce = generateNonce();
      expect(nonce).toMatch(/^[a-f0-9]{32}$/);
    });

    it('generates different nonces on each call', () => {
      const nonce1 = generateNonce();
      const nonce2 = generateNonce();
      expect(nonce1).not.toBe(nonce2);
    });

    it('generates nonces with correct hex format', () => {
      const nonce = generateNonce();
      expect(nonce).toMatch(/^[a-f0-9]{32}$/);
      expect(parseInt(nonce, 16)).not.toBeNaN();
    });

    it('uses generateSecureRandom with length 16', () => {
      const mockValues = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16];
      const restoreMock = testHelpers.mockGetRandomValues(mockValues);

      try {
        const nonce = generateNonce();
        expect(nonce).toBe('0102030405060708090a0b0c0d0e0f10');
      } finally {
        restoreMock();
      }
    });

    it('throws error when crypto API is not available', () => {
      const testFn = testHelpers.withoutCrypto(() => {
        expect(() => generateNonce()).toThrow('Crypto API not available');
      });
      testFn();
    });

    it('throws error when crypto exists but getRandomValues is missing for nonce generation', () => {
      const originalCrypto = global.crypto;
      const originalGetRandomValues = global.crypto?.getRandomValues;

      try {
        // Mock crypto without getRandomValues
        global.crypto = {};

        expect(() => generateNonce()).toThrow('Crypto API not available');
      } finally {
        global.crypto = originalCrypto;
        if (originalCrypto && originalGetRandomValues) {
          global.crypto.getRandomValues = originalGetRandomValues;
        }
      }
    });
  });

  describe('Integration tests', () => {
    it('both functions work together correctly', () => {
      const nonce = generateNonce();
      const secureRandom = generateSecureRandom(16);

      expect(nonce).toHaveLength(32);
      expect(secureRandom).toHaveLength(32);
      expect(nonce).toMatch(/^[a-f0-9]{32}$/);
      expect(secureRandom).toMatch(/^[a-f0-9]{32}$/);
    });

    it('generates sufficient entropy for security purposes', () => {
      const nonces = new Set();
      const secureRandoms = new Set();

      for (let i = 0; i < 100; i += 1) {
        nonces.add(generateNonce());
        secureRandoms.add(generateSecureRandom(16));
      }

      expect(nonces.size).toBe(100);
      expect(secureRandoms.size).toBe(100);
    });
  });

  describe('Crypto API availability checks', () => {
    it('handles the exact condition from the source code (!window.crypto || !window.crypto.getRandomValues)', () => {
      const originalCrypto = global.crypto;

      // Test case 1: window.crypto is undefined
      try {
        delete global.crypto;
        expect(() => generateSecureRandom(16)).toThrow('Crypto API not available');
      } finally {
        global.crypto = originalCrypto;
      }

      // Test case 2: window.crypto exists but getRandomValues is undefined
      try {
        global.crypto = {};
        expect(() => generateSecureRandom(16)).toThrow('Crypto API not available');
      } finally {
        global.crypto = originalCrypto;
      }

      // Test case 3: window.crypto exists and getRandomValues is null
      try {
        global.crypto = { getRandomValues: null };
        expect(() => generateSecureRandom(16)).toThrow('Crypto API not available');
      } finally {
        global.crypto = originalCrypto;
      }

      // Test case 4: window.crypto exists and getRandomValues is a function (should work)
      try {
        global.crypto = {
          getRandomValues: (array) => {
            const result = new Uint8Array(array.length);
            for (let i = 0; i < array.length; i += 1) {
              result[i] = i % 256;
            }
            array.set(result);
            return array;
          },
        };
        expect(() => generateSecureRandom(16)).not.toThrow();
      } finally {
        global.crypto = originalCrypto;
      }
    });
  });
});
