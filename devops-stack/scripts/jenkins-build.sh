#!/bin/sh
# Lance un job Jenkins et attend la fin (execute dans un conteneur docker:cli sur le reseau devops-net)
#   sh scripts/jenkins-build.sh <job> [<job> ...]
cd /work/devops-stack && . ./.env
command -v curl >/dev/null 2>&1 || apk add --no-cache curl >/dev/null
J=http://jenkins:8080
A="admin:$JENKINS_ADMIN_PASSWORD"
for i in $(seq 1 60); do curl -s -o /dev/null -f -u "$A" "$J/api/json" && break; sleep 5; done
[ -n "$WAIT_SONAR" ] && for i in $(seq 1 60); do curl -s http://sonarqube:9000/api/system/status | grep -q '"status":"UP"' && echo "sonar UP" && break; sleep 5; done
for JOB in "$@"; do
  CR=$(curl -s -c /tmp/c -u "$A" "$J/crumbIssuer/api/xml?xpath=concat(//crumbRequestField,%22:%22,//crumb)")
  N=$(curl -s -b /tmp/c -u "$A" "$J/job/$JOB/api/json?tree=nextBuildNumber" | sed -n 's/.*"nextBuildNumber":\([0-9]*\).*/\1/p')
  curl -s -b /tmp/c -u "$A" -H "$CR" -X POST "$J/job/$JOB/build" -o /dev/null -w "[$(date +%H:%M:%S)] lancement $JOB #$N : HTTP %{http_code}\n"
  for i in $(seq 1 240); do
    R=$(curl -s -u "$A" "$J/job/$JOB/$N/api/json?tree=result,building" 2>/dev/null)
    case "$R" in *'"building":false'*) break ;; esac
    sleep 10
  done
  echo "[$(date +%H:%M:%S)] $JOB #$N : $R"
  curl -s -u "$A" "$J/job/$JOB/$N/consoleText" | tail -40
  echo "-----"
done
echo FIN
