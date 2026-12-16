#!/bin/sh
set -eu

origem="${PAGELUME_ORIGEM:-https://github.com/setbox/pagelume-site/releases/latest/download}"

falhar() {
  printf 'Erro: %s\n' "$1" >&2
  exit 1
}

instalar() {
  case "$(uname -s)" in
    Darwin) arquivo="pagelume_darwin_all.tar.gz" ;;
    Linux)
      case "$(uname -m)" in
        x86_64 | amd64) arquivo="pagelume_linux_amd64.tar.gz" ;;
        aarch64 | arm64) arquivo="pagelume_linux_arm64.tar.gz" ;;
        *) falhar "não há versão do Pagelume para este processador ($(uname -m))." ;;
      esac
      ;;
    *) falhar "este instalador funciona no Mac e no Linux." ;;
  esac

  if command -v shasum >/dev/null 2>&1; then
    somar() { shasum -a 256 "$1"; }
  elif command -v sha256sum >/dev/null 2>&1; then
    somar() { sha256sum "$1"; }
  else
    falhar "falta o shasum ou o sha256sum para conferir o arquivo baixado."
  fi

  if [ -n "${PAGELUME_PASTA:-}" ]; then
    pasta="$PAGELUME_PASTA"
  elif [ -d /usr/local/bin ] && [ -w /usr/local/bin ]; then
    pasta="/usr/local/bin"
  else
    pasta="$HOME/.local/bin"
  fi

  temporaria="$(mktemp -d)"
  trap 'rm -rf "$temporaria"' EXIT
  trap 'exit 1' HUP INT TERM

  printf 'Baixando o Pagelume...\n'
  curl -fsSL "$origem/$arquivo" -o "$temporaria/$arquivo" || falhar "não foi possível baixar o Pagelume. Confira a internet e tente de novo."
  curl -fsSL "$origem/checksums.txt" -o "$temporaria/checksums.txt" || falhar "não foi possível baixar a lista de conferência."

  esperada="$(awk -v nome="$arquivo" '$2 == nome { print $1 }' "$temporaria/checksums.txt")"
  obtida="$(somar "$temporaria/$arquivo" | awk '{ print $1 }')"
  [ -n "$esperada" ] && [ "$esperada" = "$obtida" ] || falhar "o arquivo baixado não confere com o original. Nada foi instalado."

  tar -xzf "$temporaria/$arquivo" -C "$temporaria" pagelume
  mkdir -p "$pasta"
  chmod 755 "$temporaria/pagelume"
  mv -f "$temporaria/pagelume" "$pasta/pagelume"
  rm -rf "$temporaria"

  comando="$pasta/pagelume"
  if [ "$(command -v pagelume 2>/dev/null || true)" = "$comando" ]; then
    comando="pagelume"
  fi
  printf 'Pagelume instalado. Nas próximas vezes, abra com:\n\n  %s\n\n' "$comando"

  if (: </dev/tty) 2>/dev/null; then
    exec "$pasta/pagelume" </dev/tty
  fi
}

instalar
