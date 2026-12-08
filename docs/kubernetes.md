# Atelier 7 et atelier Kubernetes — Orchestration avec Minikube

**Environnement :** Windows 11 + Docker Desktop. Minikube v1.39.0 (driver `docker`, 2 CPU, 3 Go de RAM) ; kubectl v1.36 ; Kubernetes v1.37.0.

## Atelier 7 — Architecture Kubernetes (Minikube)

### Partie 1 : installer et démarrer Minikube

```
minikube start --driver=docker --cpus=2 --memory=3000 --disk-size=20g
minikube status
kubectl get nodes
kubectl cluster-info
```

Le cluster comporte un seul nœud `minikube`, à la fois **Control Plane** et **Worker Node**. `minikube start` configure automatiquement kubectl (contexte `minikube` dans `~/.kube/config`).

### Partie 2 : explorer l'architecture

`kubectl get pods -n kube-system` montre les composants du Control Plane qui tournent eux-mêmes comme des Pods :

| Pod | Rôle |
|---|---|
| `kube-apiserver` | Point d'entrée unique du cluster : kubectl lui parle en HTTPS |
| `etcd` | Base clé/valeur qui stocke l'état du cluster |
| `kube-scheduler` | Choisit le nœud sur lequel placer chaque Pod |
| `kube-controller-manager` | Boucles de contrôle (ReplicaSet, Deployment…) qui ramènent l'état réel vers l'état désiré |
| `kube-proxy` | Règles réseau des Services sur le nœud |
| `coredns` | DNS interne du cluster (résolution des noms de Services) |
| `storage-provisioner` | Spécifique à Minikube : crée les volumes |

`kubectl describe node minikube` : rôle `control-plane`, condition **Ready = True** (le kubelet fonctionne), ressources du nœud, runtime `containerd`. `minikube ssh` permet d'entrer dans le nœud et d'y voir les conteneurs du Control Plane (`crictl ps`).

### Partie 3 : le Control Plane en action

```
kubectl run test-pod --image=nginx --restart=Never
kubectl get pods -o wide
kubectl describe pod test-pod
kubectl delete pod test-pod
```

L'**apiserver** enregistre la demande dans **etcd**, le **scheduler** assigne le Pod au nœud `minikube` (événement *Scheduled*), le **kubelet** demande au runtime de télécharger l'image et de démarrer le conteneur (*Pulled*, *Started*), puis le Pod passe *Running* avec une IP du réseau des Pods (10.244.x.x).

## Atelier Kubernetes — Spring Boot, Angular et MySQL avec des manifestes

Manifestes dans le dossier `k8s-app/` du dépôt (namespace `devops`) :

```
k8s-app/
  namespace.yaml
  mysql/    secret.yaml configmap.yaml pv.yaml pvc.yaml deployment.yaml service.yaml
  backend/  configmap.yaml deployment.yaml service.yaml
  frontend/ configmap.yaml deployment.yaml service.yaml
```

| Ressource | Rôle |
|---|---|
| Secret `mysql-secret` | Identifiants MySQL, partagés par MySQL et Spring |
| ConfigMap `mysql-config` | Nom de la base (`appdb`) |
| ConfigMap `backend-config` | URL JDBC `jdbc:mysql://mysql:3306/appdb`, options JPA |
| PV `mysql-pv` + PVC `mysql-pvc` | Stockage durable de `/var/lib/mysql` (hostPath `/mnt/data/mysql`) |
| Deployment `mysql` | 1 réplica, stratégie `Recreate`, readinessProbe TCP 3306 |
| Deployment `spring-backend` | 2 réplicas, initContainer qui attend MySQL, identifiants injectés depuis le Secret |
| Deployment `frontend` | 2 réplicas (Angular servi par Nginx) |
| Services | `mysql` (ClusterIP), `spring-backend` (NodePort 30081), `frontend` (NodePort 30080) |

**Adaptations à notre application :**
- Images : les images construites pour l'atelier Docker sont retaguées `spring-backend:1.0` et `angular-frontend:1.0`, puis chargées dans le cluster avec `minikube image load` (`imagePullPolicy: IfNotPresent`).
- Frontend : au lieu de `ng serve` (trop gourmand en mémoire sur notre poste de 8 Go), le frontend est l'application Angular compilée servie par **Nginx** sur le port 4200. La configuration Nginx vient d'une **ConfigMap** `frontend-nginx` : les appels `/api/...` sont transmis au Service `spring-backend` par son nom DNS. Le navigateur n'appelle donc que le frontend.
- Notre API n'a pas de préfixe `/api` (ex. `/entreprise/all`) : via le frontend on utilise `/api/entreprise/all`, en direct sur le NodePort `localhost:30081/entreprise/all`.
- Avec Minikube (driver docker) sous Windows, les NodePorts sont rendus accessibles par `kubectl port-forward` sur les mêmes ports locaux 30080 et 30081.

Commandes de déploiement (script `15-k8s-deploy.cmd`) :

```
minikube image load spring-backend:1.0
minikube image load angular-frontend:1.0
kubectl apply -f namespace.yaml
kubectl apply -f mysql/   (secret, configmap, pv, pvc, deployment, service)
kubectl apply -f backend/
kubectl apply -f frontend/
kubectl port-forward service/frontend 30080:4200 -n devops
kubectl port-forward service/spring-backend 30081:8080 -n devops
```

## Captures demandées (rendu de l'atelier)

Chaque capture montre le nom de l'étudiant (commande `echo "Mohamed Hedi SLITI - 4SSA15"` et titre de la fenêtre).

| Capture | Contenu |
|---|---|
| ![](captures/a7-1-minikube-status-nodes.png) | Atelier 7 : `minikube status`, `kubectl get nodes`, `kubectl cluster-info` |
| ![](captures/a7-2-kube-system-node.png) | Atelier 7 : Pods du Control Plane (`kube-system`) et `describe node` |
| ![](captures/a7-3-ssh-test-pod.png) | Atelier 7 : `minikube ssh` + cycle de vie du Pod `test-pod` |
| ![](captures/k8s-1-pv-pvc-bound.png) | Capture 1 : PV et PVC au statut Bound |
| ![](captures/k8s-2-get-all.png) | Capture 2 : `kubectl get all -n devops` — tous les Pods Running et les 3 Services |
| ![](captures/k8s-3-app-angular-30080.png) | Capture 3 : application Angular sur http://localhost:30080 avec une donnée enregistrée dans MySQL |
| ![](captures/k8s-4-secret-base64.png) | Capture 4 : mot de passe du Secret décodé depuis le base64 |
| ![](captures/k8s-5-persistance-mysql.png) | Capture 5 : données retrouvées après suppression du Pod MySQL (Pod recréé, AGE 22 s) |
| ![](captures/k8s-6-configmap-rollout-restart.png) | Capture 6 : `SPRING_JPA_SHOW_SQL` avant / après `rollout restart` |


## Observations

**1. ConfigMap ou Secret ?** Une ConfigMap contient de la configuration non sensible (nom de la base, URL JDBC, options Spring) ; un Secret contient les données sensibles (utilisateur et mots de passe MySQL). Les deux sont injectés de la même façon dans les Pods (`envFrom`, `secretKeyRef`), mais séparer les secrets permet de restreindre leur accès (RBAC) et d'éviter de les mettre dans l'image ou dans le code. Ce n'est pas une protection suffisante : comme le montre la capture 4, les valeurs sont seulement encodées en base64 et n'importe qui ayant le droit de lire le Secret les décode en une commande. On remarque même que l'annotation `last-applied-configuration` de `kubectl apply` contient les valeurs en clair : il faut protéger l'accès au namespace et, en production, chiffrer etcd ou utiliser un coffre (Vault, Sealed Secrets).

**2. PV et PVC.** Le PersistentVolume représente un espace de stockage réel du cluster (ici un dossier `/mnt/data/mysql` du nœud Minikube, 1 Gi) ; le PersistentVolumeClaim est la demande de stockage faite par l'application. Kubernetes lie les deux car la classe (`manual`), le mode (`ReadWriteOnce`) et la taille correspondent : ils passent au statut **Bound** (capture 1). Le PV est une ressource d'infrastructure partagée par tout le cluster (comme un nœud), il n'appartient donc à aucun namespace ; le PVC appartient à l'application qui l'utilise, il est donc dans le namespace `devops`, comme le Deployment qui le monte.

**3. Le nom d'hôte `mysql`.** Spring se connecte à `jdbc:mysql://mysql:3306/appdb` car `mysql` est le nom du Service ClusterIP qui sert de point d'accès stable à la base. Les Pods changent d'IP à chaque recréation, le Service non. C'est **CoreDNS**, le DNS interne du cluster (Pod `coredns` dans `kube-system`), qui résout `mysql` (ou `mysql.devops.svc.cluster.local`) vers la ClusterIP du Service ; kube-proxy redirige ensuite vers le Pod MySQL. Le même mécanisme permet à Nginx (frontend) de joindre `spring-backend`.

**4. Suppression du Pod MySQL.** Le Pod `mysql-86694c6989-6p55t` a été supprimé et le ReplicaSet en a immédiatement recréé un autre (`mysql-86694c6989-fz7cc`, âge 22 s) pour revenir à 1 réplica. La ligne « avant la suppression du pod » est toujours là (capture 5) : les données ne sont pas dans le conteneur mais dans le volume (PVC/PV), indépendant du cycle de vie du Pod ; le nouveau Pod remonte le même PVC. La stratégie **Recreate** arrête l'ancien Pod avant de créer le nouveau : avec un volume `ReadWriteOnce` et une base de données, deux instances MySQL ne doivent jamais écrire en même temps dans les mêmes fichiers.

**5. Rollout restart.** Les variables d'environnement d'un conteneur sont lues une seule fois, à son démarrage : modifier la ConfigMap ne change rien dans les Pods déjà lancés (premier `grep` vide, capture 6). `kubectl rollout restart` crée de nouveaux Pods qui lisent la nouvelle ConfigMap (`SPRING_JPA_SHOW_SQL=true`). Le redémarrage suit la stratégie **RollingUpdate** du Deployment : un nouveau Pod est créé et doit être prêt (readinessProbe) avant qu'un ancien soit arrêté, donc il reste toujours au moins un Pod `spring-backend` pour répondre : l'application reste disponible.
