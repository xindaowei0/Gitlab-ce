import { s__ } from '~/locale';

/**
 * Secure Cross-Frame Messaging Encryption Utilities
 *
 * This module provides encryption/decryption for sensitive data passed between
 * Vue parent and React iframe using Web Crypto API with AES-GCM encryption.
 */

const CRYPTO_ERROR_MESSAGE = s__('Observability|Crypto operation failed');
const MAX_MESSAGE_AGE_MS = 5 * 60 * 1000;
const MIN_ENCRYPTION_KEY_LENGTH = 32;

const ENCRYPTION_CONFIG = {
  algorithm: 'AES-GCM',
  keyLength: 256,
  ivLength: 12,
  tagLength: 128,
  keyDerivationIterations: 100000,
  saltLength: 16,
  // eslint-disable-next-line @gitlab/require-i18n-strings -- Algorithm name
  keyDerivationAlgorithm: 'PBKDF2',
  hashAlgorithm: 'SHA-256',
};

const getSharedSecret = (encryptionKey) => {
  if (!encryptionKey || encryptionKey.length < MIN_ENCRYPTION_KEY_LENGTH) {
    throw new Error(s__('Observability|Valid encryption key is required for secure operation'));
  }

  return new TextEncoder().encode(encryptionKey);
};

const deriveKey = async (secret, salt) => {
  try {
    const baseKey = await crypto.subtle.importKey(
      'raw',
      secret,
      ENCRYPTION_CONFIG.keyDerivationAlgorithm,
      false,
      ['deriveKey'],
    );

    return await crypto.subtle.deriveKey(
      {
        name: ENCRYPTION_CONFIG.keyDerivationAlgorithm,
        salt,
        iterations: ENCRYPTION_CONFIG.keyDerivationIterations,
        hash: ENCRYPTION_CONFIG.hashAlgorithm,
      },
      baseKey,
      {
        name: ENCRYPTION_CONFIG.algorithm,
        length: ENCRYPTION_CONFIG.keyLength,
      },
      false,
      ['encrypt', 'decrypt'],
    );
  } catch (error) {
    throw new Error(CRYPTO_ERROR_MESSAGE);
  }
};

export const encryptPayload = async (data, origin, encryptionKey) => {
  try {
    const salt = window.crypto.getRandomValues(new Uint8Array(ENCRYPTION_CONFIG.saltLength));
    const iv = window.crypto.getRandomValues(new Uint8Array(ENCRYPTION_CONFIG.ivLength));

    const sharedSecret = getSharedSecret(encryptionKey);
    const key = await deriveKey(sharedSecret, salt);

    const plaintext = new TextEncoder().encode(JSON.stringify(data));

    const additionalData = new TextEncoder().encode(origin);
    const encrypted = await crypto.subtle.encrypt(
      {
        name: ENCRYPTION_CONFIG.algorithm,
        iv,
        additionalData,
        tagLength: ENCRYPTION_CONFIG.tagLength,
      },
      key,
      plaintext,
    );

    return {
      encrypted: Array.from(new Uint8Array(encrypted)),
      salt: Array.from(salt),
      iv: Array.from(iv),
      algorithm: ENCRYPTION_CONFIG.algorithm,
      timestamp: Date.now(),
    };
  } catch (error) {
    throw new Error(CRYPTO_ERROR_MESSAGE);
  }
};

export const decryptPayload = async (encryptedPayload, origin, encryptionKey) => {
  try {
    const { encrypted, salt, iv, algorithm, timestamp } = encryptedPayload;

    if (algorithm !== ENCRYPTION_CONFIG.algorithm) {
      throw new Error(CRYPTO_ERROR_MESSAGE);
    }

    if (Date.now() - timestamp > MAX_MESSAGE_AGE_MS) {
      throw new Error(CRYPTO_ERROR_MESSAGE);
    }

    const encryptedData = new Uint8Array(encrypted);
    const saltBytes = new Uint8Array(salt);
    const ivBytes = new Uint8Array(iv);

    const sharedSecret = getSharedSecret(encryptionKey);
    const key = await deriveKey(sharedSecret, saltBytes);

    const additionalData = new TextEncoder().encode(origin);

    const decrypted = await crypto.subtle.decrypt(
      {
        name: ENCRYPTION_CONFIG.algorithm,
        iv: ivBytes,
        additionalData,
        tagLength: ENCRYPTION_CONFIG.tagLength,
      },
      key,
      encryptedData,
    );

    const plaintext = new TextDecoder().decode(decrypted);
    return JSON.parse(plaintext);
  } catch (error) {
    throw new Error(CRYPTO_ERROR_MESSAGE);
  }
};

export const isCryptoSupported = () => {
  try {
    return Boolean(
      window.crypto &&
        window.crypto.subtle &&
        window.crypto.getRandomValues &&
        typeof window.crypto.subtle.encrypt === 'function' &&
        typeof window.crypto.subtle.decrypt === 'function' &&
        typeof window.crypto.subtle.deriveKey === 'function',
    );
  } catch {
    return false;
  }
};

export const generateSecureRandom = (length = 32) => {
  if (length <= 0 || !Number.isInteger(length)) {
    throw new Error(s__('Observability|Length must be a positive integer'));
  }
  if (!isCryptoSupported()) {
    throw new Error(s__('Observability|Crypto API not supported'));
  }

  const array = new Uint8Array(length);
  window.crypto.getRandomValues(array);
  return Array.from(array, (byte) => byte.toString(16).padStart(2, '0')).join('');
};

export const generateNonce = () => generateSecureRandom(16);
