/**
 * Discord webhook notifier for FitSense Cloud Functions.
 *
 * The webhook URL is a secret loaded from `functions/.env`
 * (`DISCORD_WEBHOOK_URL`) or the deployed process environment. It is never
 * committed. Delivery failures are logged and swallowed so monitoring never
 * blocks the triggering event.
 */

import * as logger from "firebase-functions/logger";

const DEFAULT_USERNAME = "FitSense Mobile";
const DEFAULT_TIMEOUT_MS = 5000;

/** Discord embed colours (decimal RGB). */
export const DISCORD_COLORS = {
  info: 0x5865f2,
  success: 0x2ecc71,
  warning: 0xf1c40f,
  error: 0xe74c3c,
} as const;

export type DiscordLevel = keyof typeof DISCORD_COLORS;

export interface DiscordField {
  name: string;
  value: string;
  inline?: boolean;
}

export interface DiscordMessage {
  title: string;
  description: string;
  level?: DiscordLevel;
  fields?: DiscordField[];
}

export interface DiscordSendOptions {
  webhookUrl?: string;
  username?: string;
  timeoutMs?: number;
  fetchImpl?: typeof fetch;
}

/**
 * Clip a value to Discord's embed limits without throwing away the suffix.
 * @param {string} value Raw text.
 * @param {number} limit Maximum allowed characters.
 * @return {string} Safe, truncated text.
 */
function clip(value: string, limit: number): string {
  return value.length <= limit ? value : value.slice(0, limit - 1) + "…";
}

/**
 * Read the webhook URL from the runtime environment.
 * @return {string} Trimmed webhook URL, or an empty string when disabled.
 */
export function getDiscordWebhookUrl(): string {
  return (process.env.DISCORD_WEBHOOK_URL ?? "").trim();
}

/**
 * Build the Discord webhook payload for a single notification embed.
 * @param {DiscordMessage} message Notification content.
 * @param {string} username Overridden webhook display name.
 * @return {Record<string, unknown>} JSON-serialisable Discord payload.
 */
export function buildDiscordPayload(
  message: DiscordMessage,
  username: string = DEFAULT_USERNAME
): Record<string, unknown> {
  const fields = (message.fields ?? []).map((field) => ({
    name: clip(field.name, 256),
    value: clip(field.value, 1024),
    inline: field.inline ?? true,
  }));
  const embed: Record<string, unknown> = {
    title: clip(message.title, 256),
    description: clip(message.description, 4096),
    color: DISCORD_COLORS[message.level ?? "info"],
    timestamp: new Date().toISOString(),
    footer: {text: "FitSense Mobile • Firebase Auth"},
  };
  if (fields.length > 0) {
    embed.fields = fields;
  }
  return {
    username,
    allowed_mentions: {parse: []},
    embeds: [embed],
  };
}

/**
 * Send one notification to Discord. Returns false when disabled or on error.
 * @param {DiscordMessage} message Notification content.
 * @param {DiscordSendOptions} options Test overrides and transport settings.
 * @return {Promise<boolean>} True when Discord accepted the message.
 */
export async function sendDiscordMessage(
  message: DiscordMessage,
  options: DiscordSendOptions = {}
): Promise<boolean> {
  const webhookUrl = (options.webhookUrl ?? getDiscordWebhookUrl()).trim();
  if (!webhookUrl) {
    logger.info("Discord webhook not configured; skipping notification", {
      title: message.title,
    });
    return false;
  }
  const username =
    options.username ??
    ((process.env.DISCORD_USERNAME ?? "").trim() || DEFAULT_USERNAME);
  const fetchImpl = options.fetchImpl ?? fetch;
  const timeoutMs = options.timeoutMs ?? DEFAULT_TIMEOUT_MS;
  const controller = new AbortController();
  const timer = setTimeout(() => controller.abort(), timeoutMs);
  try {
    const response = await fetchImpl(webhookUrl, {
      method: "POST",
      headers: {"Content-Type": "application/json"},
      body: JSON.stringify(
        buildDiscordPayload(message, username || DEFAULT_USERNAME)
      ),
      signal: controller.signal,
    });
    if (!response.ok) {
      logger.warn("Discord webhook returned a non-OK response", {
        status: response.status,
        title: message.title,
      });
      return false;
    }
    return true;
  } catch (error) {
    logger.warn("Discord webhook delivery failed", {
      title: message.title,
      error: error instanceof Error ? error.message : String(error),
    });
    return false;
  } finally {
    clearTimeout(timer);
  }
}
