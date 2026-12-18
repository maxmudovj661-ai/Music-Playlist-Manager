#ifndef RSA_CONTROLLER_H
#define RSA_CONTROLLER_H

#include <QObject>
#include <QString>
#include <QByteArray>
#include <QStringList>
#include <exception>
#include "RsaCore.h"

class RsaController : public QObject {
    Q_OBJECT

    // QML interfeysi kalit holatini to'g'ridan-to'g'ri o'qiy olishi uchun
    Q_PROPERTY(bool keysReady READ keysReady NOTIFY keysChanged)
    Q_PROPERTY(QString pValue READ pValue NOTIFY keysChanged)
    Q_PROPERTY(QString qValue READ qValue NOTIFY keysChanged)
    Q_PROPERTY(QString nValue READ nValue NOTIFY keysChanged)
    Q_PROPERTY(QString phiValue READ phiValue NOTIFY keysChanged)
    Q_PROPERTY(QString eValue READ eValue NOTIFY keysChanged)
    Q_PROPERTY(QString dValue READ dValue NOTIFY keysChanged)

public:
    explicit RsaController(QObject *parent = nullptr)
        : QObject(parent) {}

    bool keysReady() const { return m_keysReady; }
    QString pValue() const { return show(keys.p); }
    QString qValue() const { return show(keys.q); }
    QString nValue() const { return show(keys.n); }
    QString phiValue() const { return show(keys.phi); }
    QString eValue() const { return show(keys.e); }
    QString dValue() const { return show(keys.d); }

    // 1. RSA kalitlarini yaratish
    Q_INVOKABLE QString generateKeys(
        const QString &pText,
        const QString &qText,
        const QString &eText
    ) {
        bool pOk, qOk, eOk;

        long long p = pText.toLongLong(&pOk);
        long long q = qText.toLongLong(&qOk);
        long long e = eText.toLongLong(&eOk);

        if (!pOk || !qOk || !eOk)
            return "Xatolik: p, q va e son bo'lishi kerak.";

        try {
            keys = RsaCore::generateKeys(p, q, e);
            m_keysReady = true;
            emit keysChanged();

            return "RSA kalitlari yaratildi!\n"
                   "p = " + QString::number(keys.p) +
                   ",  q = " + QString::number(keys.q) +
                   ",  n = " + QString::number(keys.n) +
                   ",  phi(n) = " + QString::number(keys.phi) +
                   "\nOchiq kalit (e, n) = (" + QString::number(keys.e) +
                   ", " + QString::number(keys.n) + ")" +
                   "\nYopiq kalit (d, n) = (" + QString::number(keys.d) +
                   ", " + QString::number(keys.n) + ")";
        }
        catch (const std::exception &error) {
            keys = RsaCore::RSAKeys{};
            m_keysReady = false;
            emit keysChanged();
            return "Xatolik: " + QString(error.what());
        }
    }

    // 2. Xabarni shifrlash
    Q_INVOKABLE QString encryptMessage(
        const QString &messageText
    ) {
        if (!m_keysReady)
            return "Avval RSA kalitlarini yarating.";

        bool ok;
        long long message = messageText.toLongLong(&ok);

        if (!ok)
            return "Xabar butun son bo'lishi kerak.";

        try {
            long long cipher = RsaCore::encrypt(
                message, keys.e, keys.n
            );

            return "Asl xabar: " + QString::number(message) +
                   "\nShifrlangan xabar: " +
                   QString::number(cipher);
        }
        catch (const std::exception &error) {
            return "Xatolik: " + QString(error.what());
        }
    }

    // 3. Xabarni deshifrlash
    Q_INVOKABLE QString decryptMessage(
        const QString &cipherText
    ) {
        if (!m_keysReady)
            return "Avval RSA kalitlarini yarating.";

        bool ok;
        long long cipher = cipherText.toLongLong(&ok);

        if (!ok)
            return "Shifr butun son bo'lishi kerak.";

        try {
            long long message = RsaCore::decrypt(
                cipher, keys.d, keys.n
            );

            return "Deshifrlangan xabar: " +
                   QString::number(message);
        }
        catch (const std::exception &error) {
            return "Xatolik: " + QString(error.what());
        }
    }

    // 3.1 Matnni shifrlash: matn UTF-8 baytlarga ajratiladi, har bir bayt shifrlanadi
    Q_INVOKABLE QString encryptText(
        const QString &text
    ) {
        if (!m_keysReady)
            return "Avval RSA kalitlarini yarating.";

        if (keys.n <= 255)
            return "Matn uchun n > 255 bo'lishi kerak. Kattaroq p va q tanlang.";

        if (text.isEmpty())
            return "Matn bo'sh bo'lmasligi kerak.";

        try {
            const QByteArray bytes = text.toUtf8();
            QStringList parts;

            for (char ch : bytes) {
                long long value = static_cast<unsigned char>(ch);
                parts << QString::number(
                    RsaCore::encrypt(value, keys.e, keys.n)
                );
            }

            return "Asl matn: " + text +
                   "\nShifrlangan matn: " + parts.join(' ');
        }
        catch (const std::exception &error) {
            return "Xatolik: " + QString(error.what());
        }
    }

    // 3.2 Matnni deshifrlash: sonlar ketma-ketligi -> baytlar -> UTF-8 matn
    Q_INVOKABLE QString decryptText(
        const QString &cipherText
    ) {
        if (!m_keysReady)
            return "Avval RSA kalitlarini yarating.";

        const QStringList parts =
            cipherText.simplified().split(' ', Qt::SkipEmptyParts);

        if (parts.isEmpty())
            return "Shifrlangan sonlarni kiriting.";

        try {
            QByteArray bytes;

            for (const QString &part : parts) {
                bool ok;
                long long cipher = part.toLongLong(&ok);

                if (!ok)
                    return "Shifrlangan qiymatlar son bo'lishi kerak.";

                long long value = RsaCore::decrypt(
                    cipher, keys.d, keys.n
                );

                if (value < 0 || value > 255)
                    return "Deshifrlash natijasi bayt emas. "
                           "Kalit mos kelmaydi yoki shifrmatn noto'g'ri.";

                bytes.append(static_cast<char>(value));
            }

            return "Deshifrlangan matn: " + QString::fromUtf8(bytes);
        }
        catch (const std::exception &error) {
            return "Xatolik: " + QString(error.what());
        }
    }

    // 4. Elektron raqamli imzo yaratish
    Q_INVOKABLE QString signMessage(
        const QString &messageText
    ) {
        if (!m_keysReady)
            return "Avval RSA kalitlarini yarating.";

        bool ok;
        long long message = messageText.toLongLong(&ok);

        if (!ok)
            return "Xabar butun son bo'lishi kerak.";

        try {
            if (message < 0 || message >= keys.n)
                return "Xabar 0 dan n-1 gacha bo'lishi kerak.";

            // Imzo yopiq kalit yordamida yaratiladi
            long long signature = RsaCore::modPow(
                message, keys.d, keys.n
            );

            return "Asl xabar: " +
                   QString::number(message) +
                   "\nElektron imzo: " +
                   QString::number(signature);
        }
        catch (const std::exception &error) {
            return "Xatolik: " + QString(error.what());
        }
    }

    // 5. Elektron raqamli imzoni tekshirish
    Q_INVOKABLE QString verifySignature(
        const QString &messageText,
        const QString &signatureText
    ) {
        if (!m_keysReady)
            return "Avval RSA kalitlarini yarating.";

        bool messageOk, signatureOk;

        long long message = messageText.toLongLong(&messageOk);
        long long signature = signatureText.toLongLong(&signatureOk);

        if (!messageOk || !signatureOk)
            return "Xabar va imzo son bo'lishi kerak.";

        if (message < 0 || message >= keys.n)
            return "Xabar 0 dan n-1 gacha bo'lishi kerak.";

        if (signature < 0 || signature >= keys.n)
            return "Imzo 0 dan n-1 gacha bo'lishi kerak.";

        try {
            // Ochiq kalit yordamida imzoni tekshiramiz
            long long verifiedMessage = RsaCore::modPow(
                signature, keys.e, keys.n
            );

            if (verifiedMessage == message) {
                return "SIGNATURE VERIFIED!\n"
                       "Elektron imzo haqiqiy.\n"
                       "Xabar: " + QString::number(message) +
                       ",  tekshirilgan qiymat: " +
                       QString::number(verifiedMessage);
            }

            return "SIGNATURE INVALID!\n"
                   "Elektron imzo haqiqiy emas.\n"
                   "Asl xabar: " + QString::number(message) +
                   ",  tekshirilgan qiymat: " +
                   QString::number(verifiedMessage);
        }
        catch (const std::exception &error) {
            return "Xatolik: " + QString(error.what());
        }
    }

signals:
    void keysChanged();

private:
    QString show(long long value) const {
        return m_keysReady ? QString::number(value) : QStringLiteral("—");
    }

    RsaCore::RSAKeys keys{};
    bool m_keysReady = false;
};

#endif
