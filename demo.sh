#!/usr/bin/env bash
# Emite la capsula de verificacion del compuesto firmado y la verifica sin red.
#
# No necesita credenciales, ni acceso al repositorio del emisor, ni el paquete
# instalado de forma permanente: `uvx` corre el comando publicado y el verificador
# que sale dentro de la capsula es un archivo suelto que se lee entero antes de
# ejecutarlo. Necesita `uvx` (https://docs.astral.sh/uv/) y `python3`.
#
# Sale `-> cierra` si la cadena y la firma sostienen. Cambia un solo caracter de
# cualquier archivo de `capsula/` y la corrida siguiente sale `REFUTA` con rc=1.
set -eu

RAIZ=$(cd "$(dirname "$0")" && pwd)
cd "$RAIZ"

if ! command -v uvx >/dev/null 2>&1; then
  echo "falta uvx: https://docs.astral.sh/uv/getting-started/installation/" >&2
  exit 2
fi

rm -rf capsula

uvx --from "git+https://github.com/alexisromtz-lab/protocol-core@v0.3.2" protocol-componer \
  --compuesto recibos/compuesto-firmado.json \
  --firma recibos/compuesto-firmado.firma \
  --clave recibos/compuesto-firmado.pub \
  --regla reglas/regla-A-B.txt \
  --regla reglas/regla-B-C.txt \
  --capsula capsula

cd capsula

# `env -i` borra el entorno heredado: si el verificador necesitara una variable,
# una ruta o una llave, aqui se cae.
env -i "$(command -v python3)" -B verificar.py \
  --recibo compuesto.json \
  --firma compuesto.firma \
  --clave compuesto.pub \
  --regla regla-1-A-B.txt \
  --regla regla-2-B-C.txt
