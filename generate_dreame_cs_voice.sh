#!/usr/bin/env bash
set -euo pipefail

readonly ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
readonly CSV="$ROOT/dreame_cs_hlasky.csv"
readonly SOUNDS="$ROOT/sound-ogg"
readonly KEY_FILE="$HOME/.config/azure/speech.key"
readonly REGION_FILE="$HOME/.config/azure/speech.region"

usage() {
  echo "Použití: $0 HLAS [--overrides SOUBOR] [--label NAZEV]" >&2
  echo "HLAS: cs-CZ-AntoninNeural | cs-CZ-VlastaNeural" >&2
}

[[ $# -ge 1 ]] || { usage; exit 2; }
VOICE="$1"
shift
case "$VOICE" in
  cs-CZ-AntoninNeural|cs-CZ-VlastaNeural) ;;
  *) usage; exit 2 ;;
esac

LABEL="${VOICE#cs-CZ-}"
OVERLAYS=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    --overrides)
      [[ $# -ge 2 ]] || { usage; exit 2; }
      OVERLAYS="$2"
      shift 2
      ;;
    --label)
      [[ $# -ge 2 ]] || { usage; exit 2; }
      LABEL="$2"
      shift 2
      ;;
    *)
      usage
      exit 2
      ;;
  esac
done
[[ "$LABEL" =~ ^[A-Za-z0-9_-]+$ ]] || { echo "Neplatný název varianty." >&2; exit 2; }

for program in curl ffmpeg tar md5sum; do
  command -v "$program" >/dev/null || { echo "Chybí program: $program" >&2; exit 1; }
done
[[ -f "$CSV" && -d "$SOUNDS" ]] || { echo "Chybí CSV nebo sound-ogg." >&2; exit 1; }
[[ -z "$OVERLAYS" || -f "$OVERLAYS" ]] || { echo "Chybí soubor s překryvy." >&2; exit 1; }
[[ -r "$KEY_FILE" && -r "$REGION_FILE" ]] || { echo "Chybí přístup k Azure Speech konfiguraci." >&2; exit 1; }

declare -A overrides=()
declare -A base_codes=()
while IFS=';' read -r code text; do
  [[ "$code" == "Code" ]] && continue
  base_codes["$code"]=1
done < "$CSV"
if [[ -n "$OVERLAYS" ]]; then
  while IFS=';' read -r code text; do
    [[ "$code" == "Code" ]] && continue
    [[ "$code" =~ ^[0-9]+$ && -n "$text" ]] || { echo "Neplatný řádek v překryvech." >&2; exit 1; }
    [[ -n "${base_codes[$code]+x}" ]] || { echo "Neznámý kód v překryvech: $code" >&2; exit 1; }
    overrides["$code"]="$text"
  done < "$OVERLAYS"
fi

OUT="$ROOT/build/$LABEL"
OGG="$OUT/ogg"
ARCHIVE="$OUT/dreame_cs_${LABEL}.tar.gz"
INFO="$ARCHIVE.txt"
mkdir -p "$OGG"

TMP="$(mktemp -d "${TMPDIR:-/tmp}/dreame-cs-tts.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT
CURL_CONFIG="$TMP/curl.conf"
SSML="$TMP/input.ssml"
WAV="$TMP/output.wav"
KEY="$(<"$KEY_FILE")"
REGION="$(<"$REGION_FILE")"
ENDPOINT="https://${REGION}.tts.speech.microsoft.com/cognitiveservices/v1"
printf 'header = "Ocp-Apim-Subscription-Key: %s"\n' "$KEY" > "$CURL_CONFIG"
printf 'header = "Content-Type: application/ssml+xml"\nheader = "X-Microsoft-OutputFormat: riff-24khz-16bit-mono-pcm"\nheader = "User-Agent: dreame-cs"\n' >> "$CURL_CONFIG"
chmod 600 "$CURL_CONFIG"

escape_xml() {
  sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g'
}

synthesize() {
  local code="$1" text="$2" escaped target
  target="$OGG/$code.ogg"
  [[ -f "$target" ]] && { printf 'Přeskakuji hotovou hlášku %s\n' "$code"; return; }
  escaped="$(printf '%s' "$text" | escape_xml)"
  printf "<speak version='1.0' xml:lang='cs-CZ'><voice xml:lang='cs-CZ' name='%s'>%s</voice></speak>" "$VOICE" "$escaped" > "$SSML"
  curl --fail --silent --show-error --retry 2 --config "$CURL_CONFIG" --data-binary "@$SSML" -o "$WAV" "$ENDPOINT"
  ffmpeg -nostdin -hide_banner -loglevel error -y -i "$WAV" -af 'speechnorm=p=0.95:e=2.0:c=2.0:t=0.0:r=0.001' -ar 16000 -ac 1 -c:a libvorbis -b:a 56k "$target"
  printf 'Hotovo: %s\n' "$code"
}

while IFS=';' read -r code text; do
  [[ "$code" == "Code" ]] && continue
  [[ -n "$code" && -n "$text" ]] || { echo "Neplatný řádek v CSV." >&2; exit 1; }
  if [[ "$code" == s* ]]; then
    cp "$SOUNDS/${code#s}.ogg" "$OGG/${code#s}.ogg"
  else
    [[ -n "${overrides[$code]+x}" ]] && text="${overrides[$code]}"
    synthesize "$code" "$text"
  fi
done < "$CSV"

while IFS=';' read -r code text; do
  [[ "$code" == "Code" ]] && continue
  expected="$OGG/${code#s}.ogg"
  [[ -f "$expected" ]] || { echo "Chybí OGG pro kód $code." >&2; exit 1; }
done < "$CSV"

(
  cd "$OGG"
  tar -czf "$ARCHIVE" -- *.ogg
)
MD5="$(md5sum "$ARCHIVE" | awk '{print $1}')"
SIZE="$(wc -c < "$ARCHIVE")"
printf 'md5: %s\nsize: %s\n' "$MD5" "$SIZE" > "$INFO"
printf 'Balíček: %s\nMD5: %s\nVelikost: %s bajtů\n' "$ARCHIVE" "$MD5" "$SIZE"
