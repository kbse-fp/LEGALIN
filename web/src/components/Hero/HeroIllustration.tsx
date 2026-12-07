/**
 * Original line illustration for the hero: a classical columned facade in the
 * centre, the scales of justice on the right, and a section sign over an open
 * law book on the left, drawn in gold on the maroon gradient. Decorative only.
 * Drawn for LEGALIN; not traced from any photo or building.
 */

const KOLOM = Array.from({ length: 8 }, (_, i) => 452 + i * 76);

export interface HeroIllustrationProps {
  className?: string;
  /** Leaves out the section sign and book on the left, for short headers where they would sit behind text. */
  ringkas?: boolean;
}

export function HeroIllustration({ className, ringkas = false }: HeroIllustrationProps) {
  return (
    <svg
      className={className}
      viewBox="0 0 1440 560"
      preserveAspectRatio="xMidYMid slice"
      aria-hidden="true"
      focusable="false"
    >
      <defs>
        <pattern
          id="legalin-garis"
          width="14"
          height="14"
          patternUnits="userSpaceOnUse"
          patternTransform="rotate(45)"
        >
          <line x1="0" y1="0" x2="0" y2="14" stroke="currentColor" strokeWidth="1" opacity="0.07" />
        </pattern>
        <radialGradient id="legalin-cahaya" cx="50%" cy="38%" r="55%">
          <stop offset="0" stopColor="#ffffff" stopOpacity="0.12" />
          <stop offset="1" stopColor="#ffffff" stopOpacity="0" />
        </radialGradient>
      </defs>

      <rect width="1440" height="560" fill="url(#legalin-garis)" />
      <rect width="1440" height="560" fill="url(#legalin-cahaya)" />

      {/* Classical facade */}
      <g fill="none" stroke="currentColor" strokeWidth="1.5" opacity="0.22">
        <path d="M392 214 L720 92 L1048 214 Z" />
        <path d="M436 204 L720 108 L1004 204 Z" />
        <circle cx="720" cy="164" r="24" />
        <circle cx="720" cy="164" r="17" />
        <rect x="400" y="214" width="640" height="30" />
        <line x1="400" y1="226" x2="1040" y2="226" />
        {KOLOM.map((x) => (
          <g key={x}>
            <rect x={x - 22} y="244" width="44" height="10" />
            <rect x={x - 16} y="254" width="32" height="182" />
            <line x1={x - 6} y1="258" x2={x - 6} y2="432" />
            <line x1={x + 6} y1="258" x2={x + 6} y2="432" />
            <rect x={x - 22} y="436" width="44" height="8" />
          </g>
        ))}
        <rect x="392" y="444" width="656" height="14" />
        <rect x="370" y="458" width="700" height="14" />
        <rect x="348" y="472" width="744" height="14" />
      </g>

      {/* Scales of justice */}
      <g fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" opacity="0.4">
        <circle cx="1230" cy="150" r="9" />
        <line x1="1230" y1="159" x2="1230" y2="420" />
        <path d="M1180 420 H1280 L1262 438 H1198 Z" />
        <line x1="1112" y1="196" x2="1348" y2="196" />
        <circle cx="1230" cy="196" r="5" />
        <line x1="1122" y1="196" x2="1086" y2="296" />
        <line x1="1122" y1="196" x2="1158" y2="296" />
        <path d="M1074 296 Q1122 340 1170 296 Z" />
        <line x1="1338" y1="196" x2="1302" y2="296" />
        <line x1="1338" y1="196" x2="1374" y2="296" />
        <path d="M1290 296 Q1338 340 1386 296 Z" />
      </g>

      {/* Section sign over an open law book */}
      {!ringkas && (
        <g fill="none" stroke="currentColor" strokeWidth="1.75" opacity="0.32">
          <text
            x="214"
            y="318"
            textAnchor="middle"
            fontFamily="Georgia, 'Times New Roman', serif"
            fontSize="190"
            fill="currentColor"
            stroke="none"
          >
            §
          </text>
          <path d="M112 392 Q162 366 214 382 Q266 366 316 392 V446 Q266 420 214 436 Q162 420 112 446 Z" />
          <line x1="214" y1="382" x2="214" y2="436" />
          <path d="M130 400 Q168 384 200 394 M130 414 Q168 398 200 408 M228 394 Q260 384 298 400 M228 408 Q260 398 298 414" />
        </g>
      )}

      {/* Laurel line along the bottom */}
      <g fill="none" stroke="currentColor" strokeWidth="1.25" opacity="0.2">
        <line x1="0" y1="520" x2="1440" y2="520" />
        <line x1="0" y1="528" x2="1440" y2="528" />
      </g>
    </svg>
  );
}
