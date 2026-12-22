// Excerpt from fixin Admin's private source, shown for illustration. Trimmed in places.
// © 2026 AM Solutions, LLC. All rights reserved; see LICENSE in the repository root.

/**
 * A routed card link.
 *
 * Visually FxActionRow, but built here because that primitive renders a plain
 * `<a>` for `href` — which would full-page-reload an in-app route — and a
 * `<button>` otherwise, which loses middle-click and open-in-new-tab on a page
 * of destinations.
 */
function PanelLink({ href, icon: Icon, label, desc }: Panel) {
  return (
    <Link
      href={href}
      className="hover-elevate fx-card flex items-center gap-3 p-3 text-left"
    >
      <span
        aria-hidden="true"
        className="grid shrink-0 place-items-center"
        style={{
          width: 40,
          height: 40,
          borderRadius: "var(--fx-radius-thumb)",
          backgroundColor: "color-mix(in srgb, var(--fx-blue) 18%, transparent)",
        }}
      >
        <Icon size={18} style={{ color: "var(--fx-blue-light)" }} />
      </span>
      <span className="min-w-0 flex-1">
        <span className="block text-[15px] font-semibold" style={{ color: "var(--fx-ink)" }}>
          {label}
        </span>
        <span className="mt-0.5 block text-[13px]" style={{ color: "var(--fx-muted)" }}>
          {desc}
        </span>
      </span>
      <ChevronRight
        size={18}
        aria-hidden="true"
        className="shrink-0"
        style={{ color: "var(--fx-muted-deep)" }}
      />
    </Link>
  );
}
