#!/usr/bin/env bash
# Sube un archivo a Roblox por Open Cloud e imprime su rbxassetid.
#   scripts/upload-asset.sh --check             comprueba la clave sin subir nada
#   scripts/upload-asset.sh <archivo> [nombre]  sube el archivo
set -euo pipefail

root="$(cd "$(dirname "$0")/.." && pwd)"
api="https://apis.roblox.com"
die() { echo "Error: $*" >&2; exit 1; }

env_value() { sed -n "s/^$1=//p" "$root/.env" | tail -n 1 | tr -d "\r\"' "; }
[[ -f "$root/.env" ]] || die "falta .env (copia .env.example)"
key="$(env_value ROBLOX_API_KEY)"
user="$(env_value ROBLOX_USER_ID)"
[[ -n "$key" ]] || die "ROBLOX_API_KEY está vacío en .env"
[[ "$user" =~ ^[0-9]+$ ]] || die "ROBLOX_USER_ID no es válido en .env"

# La clave se pasa por descriptores, nunca como argumento visible en la lista de procesos.
request() { curl -sS --max-time 120 -H @<(printf 'x-api-key: %s\n' "$key") "$@"; }

if [[ "${1:-}" == "--check" ]]; then
	printf '%s' "$key" | jq -Rs '{apiKey: .}' |
		curl -sS --max-time 30 -H 'Content-Type: application/json' --data-binary @- \
			"$api/api-keys/v1/introspect" |
		jq '{name, enabled, expired, expirationTimeUtc, scopes}'
	exit
fi

file="${1:-}"
[[ -f "$file" ]] || die "uso: $0 --check | <archivo> [nombre]"
[[ "$file" != *[\"\\]* ]] || die "el nombre del archivo no puede contener comillas ni barras invertidas"
name="${2:-$(basename "${file%.*}")}"

case "${file##*.}" in
	png) type=Image mime=image/png ;;
	jpg | jpeg) type=Image mime=image/jpeg ;;
	bmp) type=Image mime=image/bmp ;;
	tga) type=Image mime=image/tga ;;
	mp3) type=Audio mime=audio/mpeg ;;
	ogg) type=Audio mime=audio/ogg ;;
	wav) type=Audio mime=audio/wav ;;
	flac) type=Audio mime=audio/flac ;;
	fbx) type=Model mime=model/fbx ;;
	glb) type=Model mime=model/gltf-binary ;;
	gltf) type=Model mime=model/gltf+json ;;
	rbxm | rbxmx) type=Model mime=model/x-rbxm ;;
	*) die "formato no soportado: $file" ;;
esac

metadata="$(jq -nc --arg type "$type" --arg name "$name" --arg user "$user" \
	'{assetType: $type, displayName: $name, description: "VAIVEN", creationContext: {creator: {userId: $user}}}')"
response="$(request --form-string "request=$metadata" -F "fileContent=@\"$file\";type=$mime" "$api/assets/v1/assets")"
operation="$(jq -r '.path // empty' <<<"$response" 2>/dev/null || true)"
[[ "$operation" == operations/* ]] || die "Roblox rechazó la subida: $response"

for _ in {1..30}; do
	response="$(request "$api/assets/v1/$operation")"
	if [[ "$(jq -r '.done // false' <<<"$response")" == true ]]; then
		id="$(jq -r '.response.assetId // empty' <<<"$response")"
		[[ -n "$id" ]] || die "la subida falló: $response"
		echo "rbxassetid://$id ($type, moderación: $(jq -r '.response.moderationResult.moderationState // "desconocida"' <<<"$response"))"
		exit
	fi
	sleep 2
done
die "sin respuesta tras 60 s; la operación sigue en $operation"
