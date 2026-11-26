export function launchPromoEnabled(
  _env: { MERCHANT_LAUNCH_PROMO_FREE?: string },
  _now = new Date(),
): boolean {
  // Registration stays free, including installations with the old promo flag disabled.
  return true;
}
