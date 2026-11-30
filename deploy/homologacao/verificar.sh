#!/bin/sh
set -eu

. "$(dirname "$0")/../comum.sh"
crm_carregar "${1:-homologacao-local}"

curl_img=curlimages/curl:8.23.0
base=$CRM_ORIGEM_PUBLICA
t=$(mktemp -d)
sonda=""
limpar() {
  [ -z "$sonda" ] || docker rm -f "$sonda" >/dev/null 2>&1 || true
  rm -rf "$t"
}
trap limpar EXIT

ok() { echo "ok     [$1] $2"; }
falha() { echo "FALHOU [$1] $2" >&2; exit 1; }

publico() {
  nome=$1
  shift
  curl -sS -o "$t/$nome.corpo" -D "$t/$nome.cab" -w '%{http_code}' "$@"
}
cabecalho() { tr -d '\r' < "$t/$1.cab" | sed -n "s/^$2: //Ip" | head -n 1; }
direto() { docker run --rm --network "$crm_rede" "$curl_img" -sS "$@"; }
e_spa() { cmp -s "$t/$1.corpo" "$t/index.html"; }
redirect_uri() {
  sed -n 's/.*[?&]redirect_uri=\([^&]*\).*/\1/p' | sed 's/%3A/:/g; s/%2F/\//g'
}

direto "http://frontend:8080/" > "$t/index.html"
grep -q '<div id="root">' "$t/index.html" || falha 8 "o frontend nao devolveu o index.html da SPA"

s=$(publico sessao "$base/api/session")
d=$(direto -o /dev/null -w '%{http_code} %{content_type}' "http://api:8080/api/session")
tipo=$(cabecalho sessao content-type)
[ "$s" = 401 ] && case "$tipo" in *json*) true ;; *) false ;; esac && [ "$d" = "401 $tipo" ] \
  || falha 8 "GET /api/session: proxy $s ($tipo), api direta $d"
ok 8 "GET /api/session sem cookie -> 401 $tipo, igual a api direta"

s=$(publico login "$base/oauth2/authorization/keycloak")
d=$(direto -o /dev/null -w '%{http_code}' "http://api:8080/oauth2/authorization/keycloak")
local_kc=$(cabecalho login location)
case "$local_kc" in "$KEYCLOAK_BASE_URL/realms/$KEYCLOAK_REALM/protocol/openid-connect/auth?"*) true ;; *) false ;; esac \
  && [ "$s" = 302 ] && [ "$d" = 302 ] || falha 8 "GET /oauth2/authorization/keycloak: $s, Location fora do Keycloak local, api direta $d"
ok 8 "GET /oauth2/authorization/keycloak -> 302 para $KEYCLOAK_BASE_URL/realms/$KEYCLOAK_REALM (api direta: $d)"

tr -d '\r' < "$t/login.cab" | grep -i '^set-cookie: SESSION=' >/dev/null || falha 8 "o login nao abriu o cookie SESSION"
if tr -d '\r' < "$t/login.cab" | grep -i '^set-cookie:' | grep -qi 'domain='; then
  falha 8 "cookie com Domain"
fi
ok 8 "cookie SESSION host-only (nenhum Set-Cookie com Domain)"

s=$(publico callback "$base/login/oauth2/code/keycloak")
d=$(direto -o /dev/null -w '%{http_code}' "http://api:8080/login/oauth2/code/keycloak")
[ "$s" = "$d" ] && ! e_spa callback || falha 8 "GET /login/oauth2/code/keycloak: proxy $s, api direta $d"
ok 8 "GET /login/oauth2/code/keycloak -> $s, igual a api direta, nao e o index.html"

s=$(publico sair -X POST "$base/logout")
d=$(direto -o /dev/null -w '%{http_code}' -X POST "http://api:8080/logout")
[ "$s" = "$d" ] && ! e_spa sair || falha 8 "POST /logout: proxy $s, api direta $d"
ok 8 "POST /logout -> $s, igual a api direta, nao e o index.html"

for caminho in / /qualquer/rota /apix /api /oauth2/authorization /login/oauth2/code /logout/x /logoutx /oauth2/x /login/x /actuator/health; do
  s=$(publico spa "$base$caminho")
  [ "$s" = 200 ] && e_spa spa || falha 8 "GET $caminho: $s, esperado o index.html da SPA"
done
ok 8 "/, /qualquer/rota e os vizinhos dos quatro prefixos (/apix, /api, /oauth2/authorization, /login/oauth2/code, /logout/x, /logoutx, /oauth2/x, /login/x, /actuator/health) -> 200 com o index.html da SPA"

publico cors -H "Origin: http://outra-origem.invalid" "$base/api/session" >/dev/null
publico preflight -X OPTIONS -H "Origin: http://outra-origem.invalid" -H "Access-Control-Request-Method: POST" "$base/api/session" >/dev/null
for nome in cors preflight; do
  if tr -d '\r' < "$t/$nome.cab" | grep -qi '^access-control-'; then
    falha 8 "resposta com cabecalho CORS ($nome)"
  fi
done
if grep -qi 'access-control' "$crm_raiz/deploy/aplicacao/proxy.conf.template"; then
  falha 8 "o proxy configura CORS"
fi
ok 8 "nenhum CORS: GET e pre-voo com Origin de fora sem Access-Control-*, proxy sem Access-Control"

publico host -H "Host: $CRM_HOST_SONDA" "$base/oauth2/authorization/keycloak" >/dev/null
r=$(cabecalho host location | redirect_uri)
[ "$r" = "$CRM_ESQUEMA_PUBLICO://$CRM_HOST_SONDA/login/oauth2/code/keycloak" ] \
  || falha 9 "Host $CRM_HOST_SONDA, esquema $CRM_ESQUEMA_PUBLICO: redirect_uri=$r"
ok 9 "proxy de pe ($CRM_ESQUEMA_PUBLICO): Host $CRM_HOST_SONDA -> redirect_uri=$r"

sonda=$CRM_PROJETO-sonda-https
docker rm -f "$sonda" >/dev/null 2>&1 || true
crm_dc run -d --no-deps --name "$sonda" -e CRM_ESQUEMA_PUBLICO=https proxy >/dev/null
r=""
for _ in 1 2 3 4 5 6 7 8 9 10; do
  r=$(direto -o /dev/null -w '%{redirect_url}' -H "Host: $CRM_HOST_SONDA" "http://$sonda:8080/oauth2/authorization/keycloak" 2>/dev/null | redirect_uri) && [ -n "$r" ] && break
  sleep 1
done
[ "$r" = "https://$CRM_HOST_SONDA/login/oauth2/code/keycloak" ] \
  || falha 9 "proxy com esquema https: redirect_uri=$r"
ok 9 "proxy com esquema https: Host $CRM_HOST_SONDA -> redirect_uri=$r"

crm_dc exec -T api sh -c 'test -s /run/secrets/KEYCLOAK_CLIENT_SECRET && ! printenv KEYCLOAK_CLIENT_SECRET >/dev/null' \
  || falha 10 "KEYCLOAK_CLIENT_SECRET nao chegou como arquivo de segredo, ou esta no ambiente"
ok 10 "KEYCLOAK_CLIENT_SECRET em /run/secrets na api e fora do ambiente"

perfil=$(crm_dc exec -T worker printenv SPRING_PROFILES_ACTIVE)
ehlo=$(crm_dc exec -T worker printenv MAIL_EHLO_NAME)
[ "$perfil" = prod ] && [ -n "$ehlo" ] || falha 11 "worker com perfil '$perfil' e MAIL_EHLO_NAME '$ehlo'"
destino="verificacao-$(date +%s)@homologacao.invalid"
if ! crm_dc exec -T worker java -XX:MaxRAMPercentage=40 org.springframework.boot.loader.launch.JarLauncher \
  --crm.mail.check-to="$destino" --server.port=0 > "$t/mail.log" 2>&1; then
  tail -n 20 "$t/mail.log" >&2
  falha 11 "o comando de verificacao de envio saiu diferente de 0"
fi
achados=$(direto -G --data-urlencode "query=to:$destino" "http://mailpit:8025/api/v1/search" | sed -n 's/.*"messages_count":\([0-9]*\).*/\1/p')
[ "${achados:-0}" -ge 1 ] || falha 11 "a mensagem para $destino nao esta no Mailpit"
ok 11 "worker (perfil $perfil, EHLO $ehlo): verificacao de envio saiu 0 e $destino esta no Mailpit"

previo() {
  direto -o /dev/null -D - -X OPTIONS -H "Origin: $1" -H "Access-Control-Request-Method: PUT" \
    "$CRM_STORAGE_ENDPOINT/$CRM_STORAGE_BUCKET/sonda" | tr -d '\r'
}
previo "$CRM_ORIGEM_PUBLICA" > "$t/bucket-publico"
previo "http://outra-origem.invalid" > "$t/bucket-outra"
head -n 1 "$t/bucket-publico" | grep -q ' 200' \
  && grep -qi "^access-control-allow-origin: $CRM_ORIGEM_PUBLICA$" "$t/bucket-publico" \
  && grep -qi '^access-control-allow-methods:.*PUT' "$t/bucket-publico" \
  || falha arquivos "o pre-voo do bucket para $CRM_ORIGEM_PUBLICA nao libera PUT"
head -n 1 "$t/bucket-outra" | grep -q ' 200' && falha arquivos "o pre-voo do bucket libera uma origem de fora"
ok arquivos "CORS do bucket aplicado: pre-voo PUT de $CRM_ORIGEM_PUBLICA -> 200, de outra origem -> $(head -n 1 "$t/bucket-outra" | cut -d ' ' -f 2)"

csp_ok() {
  printf '%s' "$1" | grep -q "default-src 'self'" \
    && printf '%s' "$1" | grep -q "frame-ancestors 'none'" \
    && ! printf '%s' "$1" | grep -q "unsafe-eval" \
    && ! printf '%s' "$1" | tr ';' '\n' | grep -v '^ *style-src ' | grep -q "unsafe-inline"
}
quantos() { tr -d '\r' < "$t/$1.cab" | grep -ic "^$2:" || true; }
for alvo in "spa-raiz:/" "api-sessao:/api/session" "callback-cab:/login/oauth2/code/keycloak"; do
  nome=${alvo%%:*}
  caminho=${alvo#*:}
  publico "$nome" "$base$caminho" >/dev/null
  for h in content-security-policy strict-transport-security x-content-type-options referrer-policy; do
    [ "$(quantos "$nome" "$h")" = 1 ] || falha cabecalhos "GET $caminho: $h aparece $(quantos "$nome" "$h") vezes (esperado 1)"
  done
  csp=$(cabecalho "$nome" content-security-policy)
  csp_ok "$csp" || falha cabecalhos "GET $caminho: Content-Security-Policy fora do esperado: $csp"
  ok cabecalhos "GET $caminho: Content-Security-Policy com default-src 'self' e frame-ancestors 'none', sem unsafe-eval nem unsafe-inline"
  sts=$(cabecalho "$nome" strict-transport-security)
  case "$sts" in max-age=[1-9]*) true ;; *) falha cabecalhos "GET $caminho: Strict-Transport-Security '$sts'" ;; esac
  ok cabecalhos "GET $caminho: Strict-Transport-Security: $sts"
  [ "$(cabecalho "$nome" x-content-type-options)" = nosniff ] || falha cabecalhos "GET $caminho: X-Content-Type-Options '$(cabecalho "$nome" x-content-type-options)'"
  ok cabecalhos "GET $caminho: X-Content-Type-Options: nosniff"
  rp=$(cabecalho "$nome" referrer-policy)
  case "$rp" in no-referrer|same-origin|strict-origin|strict-origin-when-cross-origin) true ;; *) falha cabecalhos "GET $caminho: Referrer-Policy '$rp'" ;; esac
  ok cabecalhos "GET $caminho: Referrer-Policy: $rp"
done

direto -o /dev/null -D - -H "Host: $CRM_HOST_SONDA" "http://$sonda:8080/" | tr -d '\r' > "$t/sonda-https.cab"
grep -qi '^strict-transport-security: max-age=[1-9]' "$t/sonda-https.cab" \
  || falha cabecalhos "proxy com esquema https sem Strict-Transport-Security"
ok cabecalhos "proxy com esquema https: $(grep -i '^strict-transport-security:' "$t/sonda-https.cab")"

case "$CRM_SEGREDOS" in
  /*) segredos=$CRM_SEGREDOS ;;
  *) segredos=$crm_raiz/deploy/$CRM_SEGREDOS ;;
esac
kc_rede=http://keycloak:${KEYCLOAK_BASE_URL##*:}
kc_interno=$kc_rede/realms/$KEYCLOAK_REALM/protocol/openid-connect/token
for servico in api worker; do
  crm_dc exec -T "$servico" sh -c 'test -s /run/secrets/KEYCLOAK_ADMIN_CLIENT_SECRET && ! printenv KEYCLOAK_ADMIN_CLIENT_SECRET >/dev/null' \
    || falha segredo "$servico: KEYCLOAK_ADMIN_CLIENT_SECRET nao chegou como arquivo de segredo, ou esta no ambiente"
  cid=$(crm_dc exec -T "$servico" printenv KEYCLOAK_ADMIN_CLIENT_ID || true)
  [ "$cid" = "$KEYCLOAK_ADMIN_CLIENT_ID" ] || falha segredo "$servico: KEYCLOAK_ADMIN_CLIENT_ID '$cid', esperado '$KEYCLOAK_ADMIN_CLIENT_ID'"
  crm_dc exec -T "$servico" cat /run/secrets/KEYCLOAK_ADMIN_CLIENT_SECRET | cmp -s - "$segredos/crm_api_client_secret" \
    || falha segredo "$servico: o segredo em /run/secrets/KEYCLOAK_ADMIN_CLIENT_SECRET nao e o de $CRM_SEGREDOS/crm_api_client_secret"
  cod=$(crm_dc exec -T "$servico" cat /run/secrets/KEYCLOAK_ADMIN_CLIENT_SECRET \
    | docker run -i --rm --network "$crm_rede" "$curl_img" -s -o /dev/null -w '%{http_code}' \
      -d grant_type=client_credentials --data-urlencode "client_id=$cid" --data-urlencode "client_secret@-" "$kc_interno")
  [ "$cod" = 200 ] || falha segredo "$servico: client_credentials de $cid com o segredo do conteiner -> $cod"
  ok segredo "$servico: KEYCLOAK_ADMIN_CLIENT_ID=$cid; KEYCLOAK_ADMIN_CLIENT_SECRET em /run/secrets, fora do ambiente, igual ao arquivo de segredos e aceito pelo Keycloak (client_credentials -> 200; valor nao impresso)"
done

adm_token=$(docker run -i --rm --network "$crm_rede" "$curl_img" -sS \
  -d grant_type=password -d client_id=admin-cli --data-urlencode "username=$KEYCLOAK_ADMIN_USER" --data-urlencode "password@-" \
  "$kc_rede/realms/master/protocol/openid-connect/token" < "$segredos/keycloak_admin_password" | jq -r .access_token)
[ -n "$adm_token" ] && [ "$adm_token" != null ] || falha segredo "sem token de admin do master do Keycloak de teste"
adm() { printf 'Authorization: Bearer %s\n' "$adm_token" | docker run -i --rm --network "$crm_rede" "$curl_img" -fsS -H @- "$kc_rede/admin/realms/$KEYCLOAK_REALM$1"; }
sa=$(adm "/users?username=service-account-$KEYCLOAK_ADMIN_CLIENT_ID&exact=true" | jq -r '.[0].id')
rm_id=$(adm "/clients?clientId=realm-management" | jq -r '.[0].id')
efetivos=$(adm "/users/$sa/role-mappings/clients/$rm_id/composite" | jq -r '[.[].name] | sort | join(" ")')
[ "$efetivos" = "manage-users query-groups query-users view-users" ] \
  || falha segredo "conta de servico $KEYCLOAK_ADMIN_CLIENT_ID com papeis efetivos do realm-management: $efetivos"
outros=$(adm "/users/$sa/role-mappings" | jq -r --arg d "default-roles-$KEYCLOAK_REALM" \
  '([.realmMappings[]?.name | select(. != $d)] + [(.clientMappings // {}) | keys[] | select(. != "realm-management")]) | join(" ")')
[ -z "$outros" ] || falha segredo "conta de servico $KEYCLOAK_ADMIN_CLIENT_ID com papeis alem do realm-management: $outros"
ok segredo "conta de servico $KEYCLOAK_ADMIN_CLIENT_ID: papeis efetivos do realm-management = $efetivos; nenhum outro papel (sem realm-admin)"

admin_env=$(crm_dc exec -T api printenv CRM_BOOTSTRAP_ADMIN_EMAIL || true)
[ -n "$CRM_BOOTSTRAP_ADMIN_EMAIL" ] && [ "$admin_env" = "$CRM_BOOTSTRAP_ADMIN_EMAIL" ] \
  || falha admin "api com CRM_BOOTSTRAP_ADMIN_EMAIL '$admin_env', esperado '$CRM_BOOTSTRAP_ADMIN_EMAIL'"
adm "/users?email=$CRM_BOOTSTRAP_ADMIN_EMAIL&exact=true" | jq -e 'length == 1 and .[0].emailVerified and .[0].enabled' >/dev/null \
  || falha admin "$CRM_BOOTSTRAP_ADMIN_EMAIL nao e uma pessoa verificada do realm de teste"
linha=$(crm_dc exec -T postgres psql -U postgres -d crm -tAc "select status || ' ' || is_admin from app_user where email = '$CRM_BOOTSTRAP_ADMIN_EMAIL'")
case "$linha" in "INVITED true"|"ACTIVE true") true ;; *) falha admin "app_user de $CRM_BOOTSTRAP_ADMIN_EMAIL: '$linha'" ;; esac
ok admin "api com CRM_BOOTSTRAP_ADMIN_EMAIL=$CRM_BOOTSTRAP_ADMIN_EMAIL, pessoa verificada do realm de teste; app_user $linha"
