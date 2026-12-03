#!/bin/sh
# Regenere le token SonarQube et redemarre Jenkins (si le token a ete perdu)
cd /work/devops-stack && . ./.env
command -v curl >/dev/null 2>&1 || apk add --no-cache curl >/dev/null
S=http://host.docker.internal:9000
TOKEN=$(curl -s -u "admin:$SONAR_ADMIN_PASSWORD" -X POST "$S/api/user_tokens/generate" -d "name=jenkins-$(date +%s)" -d "type=GLOBAL_ANALYSIS_TOKEN" | sed -n 's/.*"token":"\([^"]*\)".*/\1/p')
[ -n "$TOKEN" ] && sed -i "s/^SONAR_TOKEN=.*/SONAR_TOKEN=$TOKEN/" .env && docker compose up -d --force-recreate jenkins && echo "token renouvele"
