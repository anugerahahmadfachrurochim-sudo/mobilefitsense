/**
 * Import function triggers from their respective submodules:
 *
 * import {onCall} from "firebase-functions/v2/https";
 * import {onDocumentWritten} from "firebase-functions/v2/firestore";
 *
 * See a full list of supported triggers at https://firebase.google.com/docs/functions
 */

import {setGlobalOptions} from "firebase-functions";
import {onUserCreated} from "firebase-functions/v2/identity";
import {sendDiscordMessage} from "./discord";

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

/**
 * Announce every new FitSense account in the mobile Discord channel.
 * The webhook URL lives in functions/.env and is never committed.
 */
export const onNewUser = onUserCreated(async (event) => {
  const user = event.data;
  const providers = (user.providerData ?? [])
    .map((info) => info.providerId)
    .filter((providerId): providerId is string => Boolean(providerId));
  const method = providers.length > 0 ? providers.join(", ") : "unknown";
  await sendDiscordMessage({
    title: "Pengguna FitSense baru / New FitSense user",
    description:
      "Akun baru terdaftar lewat Firebase Authentication.\n" +
      "A new account signed up through Firebase Authentication.",
    level: "success",
    fields: [
      {name: "Metode / Method", value: method, inline: true},
      {name: "Project", value: event.project ?? "fitsense", inline: true},
    ],
  });
});
