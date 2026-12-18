#ifndef RSA_CORE_H
#define RSA_CORE_H

#include <stdexcept>

class RsaCore {
public:

    // RSA kalitlari uchun ma'lumotlar tuzilmasi
    struct RSAKeys {
        long long p;
        long long q;
        long long n;
        long long phi;
        long long e;
        long long d;
    };


    // 1. Sonning tub ekanligini tekshirish
    static bool isPrime(long long number) {

        if (number < 2)
            return false;

        for (long long i = 2; i <= number / i; i++) {

            if (number % i == 0)
                return false;
        }

        return true;
    }


    // 2. Evklid algoritmi orqali EKUBni topish
    static long long gcd(long long a, long long b) {

        while (b != 0) {

            long long remainder = a % b;

            a = b;
            b = remainder;
        }

        return a;
    }


    // 3. Kengaytirilgan Evklid algoritmi
    static long long extendedGcd(
        long long a,
        long long b,
        long long &x,
        long long &y
    ) {

        // Rekursiyaning to'xtash sharti
        if (b == 0) {

            x = 1;
            y = 0;

            return a;
        }

        // Rekursiv chaqiruv
        long long x1, y1;

        long long result = extendedGcd(
            b,
            a % b,
            x1,
            y1
        );

        // Koeffitsiyentlarni hisoblash
        x = y1;
        y = x1 - (a / b) * y1;

        return result;
    }


    // 4. Modular teskari elementni topish
    static long long modInverse(
        long long e,
        long long phi
    ) {

        long long x, y;

        long long result = extendedGcd(
            e,
            phi,
            x,
            y
        );

        if (result != 1)
            throw std::invalid_argument(
                "Modular inverse does not exist"
            );

        return (x % phi + phi) % phi;
    }


    // 5. Tezkor modular darajaga oshirish
    static long long modPow(
        long long base,
        long long exponent,
        long long modulus
    ) {

        if (modulus <= 0 || exponent < 0)
            throw std::invalid_argument(
                "Invalid modular arithmetic parameters"
            );

        long long result = 1;

        base = base % modulus;

        while (exponent > 0) {

            if (exponent % 2 == 1)
                result = (result * base) % modulus;

            base = (base * base) % modulus;

            exponent = exponent / 2;
        }

        return result;
    }


    // 6. RSA kalitlarini yaratish
    static RSAKeys generateKeys(
        long long p,
        long long q,
        long long e
    ) {

        // p va q tub son bo'lishi kerak
        if (!isPrime(p) || !isPrime(q) || p == q)
            throw std::invalid_argument(
                "p and q must be different prime numbers"
            );

        // n^2 long long ga sig'ishi uchun (modPow to'lib ketmasligi uchun)
        if (p > 3037000499LL / q)
            throw std::invalid_argument(
                "n = p * q is too large (max 3037000499)"
            );

        // n = p * q
        long long n = p * q;

        // Euler funksiyasi
        long long phi = (p - 1) * (q - 1);

        // e va phi o'zaro tub bo'lishi kerak
        if (e <= 1 || e >= phi || gcd(e, phi) != 1)
            throw std::invalid_argument(
                "Invalid public exponent"
            );

        // Yopiq kalitni hisoblash
        long long d = modInverse(e, phi);

        return {p, q, n, phi, e, d};
    }


    // 7. Xabarni shifrlash
    static long long encrypt(
        long long message,
        long long e,
        long long n
    ) {

        if (message < 0 || message >= n)
            throw std::invalid_argument(
                "Message must be between 0 and n-1"
            );

        return modPow(message, e, n);
    }


    // 8. Xabarni deshifrlash
    static long long decrypt(
        long long cipher,
        long long d,
        long long n
    ) {

        if (cipher < 0 || cipher >= n)
            throw std::invalid_argument(
                "Ciphertext must be between 0 and n-1"
            );

        return modPow(cipher, d, n);
    }

};

#endif
