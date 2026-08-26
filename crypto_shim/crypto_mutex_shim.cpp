/*
 * SPDX-FileCopyrightText: The LineageOS Project
 * SPDX-License-Identifier: Apache-2.0
 *
 * The stock MTK aee_aedv/aee_aedv64 binaries were built against a libcrypto
 * that exported the legacy OpenSSL CRYPTO_MUTEX_* C symbols. Android 17's
 * BoringSSL only provides the bssl::CRYPTO_MUTEX_* C++ variants, so the
 * binaries fail to link. Export the old C names backed by a single rwlock;
 * BoringSSL manages its own internal locking, so this is only used by the
 * legacy app-level lock calls.
 */

#include <pthread.h>

namespace {
pthread_rwlock_t gLock = PTHREAD_RWLOCK_INITIALIZER;
}  // namespace

extern "C" {

__attribute__((used, visibility("default"))) void CRYPTO_MUTEX_lock_read(int) {
    pthread_rwlock_rdlock(&gLock);
}

__attribute__((used, visibility("default"))) void CRYPTO_MUTEX_lock_write(int) {
    pthread_rwlock_wrlock(&gLock);
}

__attribute__((used, visibility("default"))) void CRYPTO_MUTEX_unlock_read(int) {
    pthread_rwlock_unlock(&gLock);
}

__attribute__((used, visibility("default"))) void CRYPTO_MUTEX_unlock_write(int) {
    pthread_rwlock_unlock(&gLock);
}

}  // extern "C"
