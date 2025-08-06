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
  const TEST_CONSTANTS = {
    DEFAULT_LENGTH: 32,
    DEFAULT_OUTPUT_LENGTH: 64,
    NONCE_LENGTH: 16,
    NONCE_OUTPUT_LENGTH: 32,
    SAMPLE_LENGTH: 8,
    SAMPLE_OUTPUT_LENGTH: 16,
  };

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

    expectValidHex(value, expectedLength) {
      return {
        toMatch: () => expect(value).toMatch(new RegExp(`^[a-f0-9]{${expectedLength}}$`)),
        toBeValid: () => expect(parseInt(value, 16)).not.toBeNaN(),
      };
    },

    runCryptoApiTests(functionName, testFunction) {
      describe(`${functionName} crypto API error handling`, () => {
        it('throws error when crypto API is not available', () => {
          const testFn = this.withoutCrypto(() => {
            expect(() => testFunction()).toThrow('Crypto API not available');
          });
          testFn();
        });

        it('throws error when crypto exists but getRandomValues is missing', () => {
          const originalCrypto = global.crypto;
          const originalGetRandomValues = global.crypto?.getRandomValues;

          try {
            global.crypto = {};
            expect(() => testFunction()).toThrow('Crypto API not available');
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
            expect(() => testFunction()).toThrow('Crypto API not available');
          } finally {
            global.crypto = originalCrypto;
          }
        });
      });
    },
  };

  beforeAll(testHelpers.setupCrypto);

  describe('generateSecureRandom', () => {
    it('generates a hex string of the specified length', () => {
      const result = generateSecureRandom(TEST_CONSTANTS.NONCE_LENGTH);
      testHelpers.expectValidHex(result, TEST_CONSTANTS.NONCE_OUTPUT_LENGTH).toMatch();
      testHelpers.expectValidHex(result, TEST_CONSTANTS.NONCE_OUTPUT_LENGTH).toBeValid();
    });

    it('uses default length when no length is provided', () => {
      const result = generateSecureRandom();
      testHelpers.expectValidHex(result, TEST_CONSTANTS.DEFAULT_OUTPUT_LENGTH).toMatch();
      testHelpers.expectValidHex(result, TEST_CONSTANTS.DEFAULT_OUTPUT_LENGTH).toBeValid();
    });

    it('generates unique values for each invocation', () => {
      const result1 = generateSecureRandom(TEST_CONSTANTS.SAMPLE_LENGTH);
      const result2 = generateSecureRandom(TEST_CONSTANTS.SAMPLE_LENGTH);
      expect(result1).not.toBe(result2);
    });

    it('generates values with correct hex format', () => {
      const result = generateSecureRandom(4);
      testHelpers.expectValidHex(result, 8).toMatch();
      testHelpers.expectValidHex(result, 8).toBeValid();
    });

    it('throws error for non-positive length', () => {
      expect(() => generateSecureRandom(0)).toThrow('Length must be a positive integer');
      expect(() => generateSecureRandom(-1)).toThrow('Length must be a positive integer');
    });

    it('throws error for non-integer length', () => {
      const invalidInputs = [3.5, '16', null];
      invalidInputs.forEach((input) => {
        expect(() => generateSecureRandom(input)).toThrow('Length must be a positive integer');
      });
    });

    it('uses default length when undefined is passed', () => {
      const result = generateSecureRandom(undefined);
      testHelpers.expectValidHex(result, TEST_CONSTANTS.DEFAULT_OUTPUT_LENGTH).toMatch();
      testHelpers.expectValidHex(result, TEST_CONSTANTS.DEFAULT_OUTPUT_LENGTH).toBeValid();
    });

    it('accepts all positive integer lengths', () => {
      const validLengths = [1, 100, 1000];
      validLengths.forEach((length) => {
        expect(() => generateSecureRandom(length)).not.toThrow();
      });
    });

    it('produces hex strings with length twice the input length', () => {
      const testCases = [1, 8, 16, 32];

      testCases.forEach((inputLength) => {
        const result = generateSecureRandom(inputLength);
        expect(result).toHaveLength(inputLength * 2);
        expect(result).toMatch(/^[a-f0-9]+$/);
      });
    });

    testHelpers.runCryptoApiTests('generateSecureRandom', () => generateSecureRandom(16));
  });

  describe('generateNonce', () => {
    it('generates a nonce with correct length and format', () => {
      const nonce = generateNonce();
      testHelpers.expectValidHex(nonce, TEST_CONSTANTS.NONCE_OUTPUT_LENGTH).toMatch();
      testHelpers.expectValidHex(nonce, TEST_CONSTANTS.NONCE_OUTPUT_LENGTH).toBeValid();
    });

    it('generates unique nonces for each invocation', () => {
      const nonce1 = generateNonce();
      const nonce2 = generateNonce();
      expect(nonce1).not.toBe(nonce2);
    });

    it('generates a nonce with exactly 32 hex characters', () => {
      const nonce = generateNonce();
      expect(nonce).toHaveLength(32);
      expect(nonce).toMatch(/^[a-f0-9]{32}$/);
    });

    testHelpers.runCryptoApiTests('generateNonce', generateNonce);
  });

  describe('Integration tests', () => {
    it('both functions work together correctly', () => {
      const nonce = generateNonce();
      const secureRandom = generateSecureRandom(TEST_CONSTANTS.NONCE_LENGTH);

      expect(nonce).toHaveLength(TEST_CONSTANTS.NONCE_OUTPUT_LENGTH);
      expect(secureRandom).toHaveLength(TEST_CONSTANTS.NONCE_OUTPUT_LENGTH);
      testHelpers.expectValidHex(nonce, TEST_CONSTANTS.NONCE_OUTPUT_LENGTH).toMatch();
      testHelpers.expectValidHex(nonce, TEST_CONSTANTS.NONCE_OUTPUT_LENGTH).toBeValid();
      testHelpers.expectValidHex(secureRandom, TEST_CONSTANTS.NONCE_OUTPUT_LENGTH).toMatch();
      testHelpers.expectValidHex(secureRandom, TEST_CONSTANTS.NONCE_OUTPUT_LENGTH).toBeValid();
    });

    it('generates sufficient entropy for security purposes', () => {
      const testIterations = 100;
      const nonces = new Set();
      const secureRandoms = new Set();

      for (let i = 0; i < testIterations; i += 1) {
        nonces.add(generateNonce());
        secureRandoms.add(generateSecureRandom(TEST_CONSTANTS.NONCE_LENGTH));
      }

      expect(nonces.size).toBe(testIterations);
      expect(secureRandoms.size).toBe(testIterations);
    });
  });
});
