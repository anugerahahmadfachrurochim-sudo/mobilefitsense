/**
 * Import function triggers from their respective submodules:
 *
 * import {onCall} from "firebase-functions/v2/https";
 * import {onDocumentWritten} from "firebase-functions/v2/firestore";
 *
 * See a full list of supported triggers at https://firebase.google.com/docs/functions
 */

import {setGlobalOptions} from "firebase-functions";
import {HttpsError, onCall} from "firebase-functions/v2/https";
import * as logger from "firebase-functions/logger";
import {sendMail} from "./mail";

// For cost control, you can set the maximum number of containers that can be
// running at the same time. This helps mitigate the impact of unexpected
// traffic spikes by instead downgrading performance. This limit is a
// per-function limit. You can override the limit for each function using the
// `maxInstances` option in the function's options, e.g.
// `onRequest({ maxInstances: 5 }, (req, res) => { ... })`.
// NOTE: setGlobalOptions does not apply to functions using the v1 API. V1
// functions should each use functions.runWith({ maxInstances: 10 }) instead.
// In the v1 API, each function can only serve one request per container, so
// this will be the maximum concurrent request count.
setGlobalOptions({maxInstances: 10});

const MAX_SUBJECT_LENGTH = 200;
const MAX_BODY_LENGTH = 10_000;

/**
 * Callable: kirim email ke alamat email pemilik akun yang sedang login.
 *
 * Penerima sengaja TIDAK diambil dari input client, supaya function ini tidak
 * bisa disalahgunakan sebagai relay spam. Kalau butuh kirim ke alamat lain
 * (misalnya form kontak ke tim support), buat function terpisah dengan
 * penerima tetap di server.
 *
 * Contoh pemanggilan dari Flutter:
 *   await FirebaseFunctions.instance.httpsCallable('sendEmail').call({
 *     'subject': 'Halo',
 *     'text': 'Isi email',
 *   });
 */
export const sendEmail = onCall(async (request) => {
  const auth = request.auth;
  if (!auth) {
    throw new HttpsError("unauthenticated", "Harus login dulu.");
  }
  const email = auth.token.email;
  if (!email) {
    throw new HttpsError(
      "failed-precondition",
      "Akun ini tidak memiliki alamat email."
    );
  }

  const data = request.data as {
    subject?: unknown;
    text?: unknown;
    html?: unknown;
  } | null;

  const subject =
    typeof data?.subject === "string" ? data.subject.trim() : "";
  const text = typeof data?.text === "string" ? data.text.trim() : "";
  const html = typeof data?.html === "string" ? data.html : undefined;

  if (!subject) {
    throw new HttpsError("invalid-argument", "subject wajib diisi.");
  }
  if (!text && !html) {
    throw new HttpsError("invalid-argument", "text atau html wajib diisi.");
  }
  if (subject.length > MAX_SUBJECT_LENGTH) {
    throw new HttpsError("invalid-argument", "subject terlalu panjang.");
  }
  const tooLong =
    text.length > MAX_BODY_LENGTH || (html?.length ?? 0) > MAX_BODY_LENGTH;
  if (tooLong) {
    throw new HttpsError("invalid-argument", "isi email terlalu panjang.");
  }

  try {
    await sendMail({to: email, subject, text, html});
  } catch (error) {
    logger.error("Gagal mengirim email", {error});
    throw new HttpsError("internal", "Email gagal dikirim, coba lagi nanti.");
  }

  return {sent: true};
});
