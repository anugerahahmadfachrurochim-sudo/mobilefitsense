/**
 * Helper pengiriman email lewat Gmail SMTP (nodemailer).
 *
 * Kredensial dibaca dari environment variables di functions/.env:
 *   GMAIL_USER=alamat@gmail.com
 *   GMAIL_APP_PASSWORD=app-password-16-karakter
 *
 * GMAIL_APP_PASSWORD bukan password akun Gmail biasa, melainkan "App Password"
 * 16 karakter. Aktifkan 2-Step Verification dulu, lalu buat di:
 * https://myaccount.google.com/apppasswords
 *
 * Catatan keamanan: untuk produksi, Cloud Secret Manager lebih aman daripada
 * .env. Tapi .env didukung dan tidak ikut ter-commit (lihat .gitignore).
 */
import * as nodemailer from "nodemailer";

export interface MailOptions {
  to: string;
  subject: string;
  text: string;
  html?: string;
  replyTo?: string;
}

/**
 * Membuat transporter nodemailer untuk Gmail SMTP.
 * @return {nodemailer.Transporter} Transporter siap pakai.
 */
export function createTransporter(): nodemailer.Transporter {
  const user = process.env.GMAIL_USER;
  const pass = process.env.GMAIL_APP_PASSWORD;
  if (!user || !pass) {
    throw new Error(
      "GMAIL_USER / GMAIL_APP_PASSWORD belum diisi di functions/.env"
    );
  }
  return nodemailer.createTransport({
    host: "smtp.gmail.com",
    port: 465,
    secure: true,
    auth: {user, pass},
  });
}

/**
 * Mengirim satu email lewat Gmail SMTP.
 * @param {MailOptions} options Penerima, subjek, dan isi email.
 * @return {Promise<void>} Selesai saat email diterima server SMTP.
 */
export async function sendMail(options: MailOptions): Promise<void> {
  const transporter = createTransporter();
  await transporter.sendMail({
    from: `FitSense <${process.env.GMAIL_USER}>`,
    ...options,
  });
}
