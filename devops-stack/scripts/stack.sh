#!/bin/sh
# Demarre la stack DevOps (execute dans un conteneur docker:cli avec le socket Docker de l'hote)
#   docker run --rm -v //var/run/docker.sock:/var/run/docker.sock -v "<repo>:/work" -w /work/devops-stack docker:cli sh scripts/stack.sh
set -u
cd /work/devops-stack
log() { echo "[$(date +%H:%M:%S)] $*"; }

command -v curl >/dev/null 2>&1 || apk add --no-cache curl >/dev/null
docker compose version >/dev/null 2>&1 || apk add --no-cache docker-cli-compose >/dev/null

# 1. Liberer la memoire et le port 8080 : arreter (sans supprimer) les conteneurs des autres projets
NOTRE_STACK="devops-toolbox jenkins sonarqube registry prometheus grafana mysql backend-app gp-mysql gp-backend gp-frontend gp-adminer"
MOI=$(hostname)
for c in $(docker ps --format '{{.Names}}'); do
  case "$(docker inspect -f '{{.Id}}' "$c")" in "$MOI"*) continue ;; esac
  case " $NOTRE_STACK " in *" $c "*) ;; *) log "arret du conteneur $c (autre projet)"; docker stop "$c" >/dev/null; echo "$c" >> conteneurs-arretes.txt ;; esac
done

# 2. Fichier .env (mots de passe locaux, non versionne)
if [ ! -f .env ]; then
  cat > .env <<ENV
JENKINS_ADMIN_PASSWORD=Jenkins4SSA15!
SONAR_ADMIN_PASSWORD=Sonar4SSA15-Hedi!
REGISTRY_USER=devops
REGISTRY_PASSWORD=Registry4SSA15
GRAFANA_ADMIN_PASSWORD=Grafana4SSA15!
GIT_REPO_URL=${GIT_REPO_URL:-https://github.com/hedi-sliti/4SSA15-MohamedHediSliti.git}
SONAR_TOKEN=a-generer
ENV
  log ".env cree"
fi
. ./.env

# 3. Services sans dependance
log "build + demarrage : registry, sonarqube, prometheus, grafana"
docker compose up -d --build registry sonarqube prometheus grafana || exit 1

# 4. Initialisation SonarQube (mot de passe admin, projet, token, webhook vers Jenkins)
S=http://host.docker.internal:9000
log "attente de SonarQube..."
for i in $(seq 1 120); do
  st=$(curl -s $S/api/system/status | sed -n 's/.*"status":"\([A-Z_]*\)".*/\1/p')
  [ "$st" = "UP" ] && break
  sleep 5
done
log "SonarQube : ${st:-?}"
if [ "$SONAR_TOKEN" = "a-generer" ] && [ "$st" = "UP" ]; then
  curl -s -u admin:admin -X POST "$S/api/users/change_password" \
       --data-urlencode "login=admin" --data-urlencode "previousPassword=admin" --data-urlencode "password=$SONAR_ADMIN_PASSWORD" >/dev/null
  A="admin:$SONAR_ADMIN_PASSWORD"
  curl -s -u "$A" -X POST "$S/api/projects/create" -d "project=4SSA15-MohamedHediSliti" \
       --data-urlencode "name=Gestion des projets - Mohamed Hedi SLITI (4SSA15)" >/dev/null
  TOKEN=$(curl -s -u "$A" -X POST "$S/api/user_tokens/generate" -d "name=jenkins-$(date +%s)" -d "type=GLOBAL_ANALYSIS_TOKEN" | sed -n 's/.*"token":"\([^"]*\)".*/\1/p')
  curl -s -u "$A" -X POST "$S/api/webhooks/create" -d "name=Jenkins" -d "url=http://jenkins:8080/sonarqube-webhook/" >/dev/null
  if [ -n "$TOKEN" ]; then
    sed -i "s/^SONAR_TOKEN=.*/SONAR_TOKEN=$TOKEN/" .env
    log "token SonarQube genere et enregistre dans .env"
  else
    log "ERREUR : token SonarQube non genere"
  fi
fi

# 5. Jenkins (image personnalisee : Maven, client Docker, plugins, JCasC)
log "build + demarrage : jenkins (premier build : plusieurs minutes)"
docker compose up -d --build jenkins || exit 1
for i in $(seq 1 90); do
  code=$(curl -s -o /dev/null -w '%{http_code}' http://host.docker.internal:8080/login)
  [ "$code" = "200" ] && break
  sleep 5
done
log "Jenkins /login : HTTP $code"
docker compose ps
docker stats --no-stream --format '{{.Name}} {{.MemUsage}}'
log "FIN"
