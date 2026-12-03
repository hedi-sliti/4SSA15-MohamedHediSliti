# Atelier 1 — Installation et configuration de l'environnement

**Option retenue : Option 2 (Windows) — WSL 2 + Docker Desktop.**

Le PC de travail est sous Windows 11. Plutôt qu'une VM VirtualBox/Vagrant (192.168.33.10), tout l'outillage DevOps
tourne dans **Docker Desktop**, qui s'appuie lui-même sur **WSL 2**. C'est l'option 2 de l'énoncé, enrichie de Docker.

| Élément | Version / état |
|---|---|
| Windows + WSL 2 | distribution `docker-desktop` (moteur Docker) + `Ubuntu-22.04` |
| Docker Desktop | moteur 29.8.2 (4 Go de RAM alloués à la VM WSL) |
| Java | JDK 17 (Eclipse Adoptium) sur le poste, JDK 21 dans Jenkins |
| Maven | 3.9.11 sur le poste, 3.8 dans Jenkins |
| Git | 2.53 |

## Commandes de vérification

```powershell
wsl -l -v                 # distributions WSL et version 2
wsl -d Ubuntu-22.04 -- lsb_release -a
docker version
docker run hello-world
java -version
mvn -v
git --version
```

## Correspondance avec la VM du cours

| VM Vagrant du cours | Ici |
|---|---|
| `http://192.168.33.10:8080` (Jenkins) | `http://localhost:8080` |
| `http://192.168.33.10:9000` (SonarQube) | `http://localhost:9000` |
| `install_devops_tools.sh` | `devops-stack/` (images Docker construites automatiquement) |

Captures : `captures/atelier1-*.png`
