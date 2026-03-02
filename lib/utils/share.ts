import { S } from "@/lib/strings";

export async function shareInviteCode(code: string): Promise<void> {
  const text = `${S.shareMessage}\n${S.enterCode} ${code}`;

  if (navigator.share) {
    await navigator.share({ text });
  } else {
    await navigator.clipboard.writeText(code);
  }
}
