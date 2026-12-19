# TP 28 — Analyse de la qualité du code avec SonarQube (local, Docker)

**Auteur :** Hibatalah Hamrani — 5IIR, EMSI Marrakech
**Cours :** Architecture Microservices — Pr. Lachgar

## Objectif

Lancer SonarQube en local avec Docker, créer un projet manuellement, analyser un projet Java Maven (`ms_banque`, une API REST Spring de gestion de comptes bancaires) avec le scanner Maven, puis lire les résultats : Quality Gate, issues et mesures.

## Environnement

| Élément | Valeur |
|---|---|
| OS | Windows 11 (PowerShell) |
| SonarQube | Community Build v26.12 (image Docker `sonarqube:community`) |
| Port | `9001` sur le PC → `9000` dans le conteneur (le port 9000 était déjà occupé) |
| Projet analysé | `ms_banque` (Spring Boot, Maven) |

## 1. Lancer SonarQube avec Docker

```powershell
docker volume create tp28_sonarqube_data
docker volume create tp28_sonarqube_logs
docker volume create tp28_sonarqube_extensions
docker run -d --name tp28-sonarqube -p 9001:9000 `
  -v tp28_sonarqube_data:/opt/sonarqube/data `
  -v tp28_sonarqube_logs:/opt/sonarqube/logs `
  -v tp28_sonarqube_extensions:/opt/sonarqube/extensions `
  sonarqube:community
docker ps
```

Les trois volumes gardent les données, les logs et les plugins si le conteneur est supprimé.

![Volumes et conteneur SonarQube](screenshots/01-docker-run.png)

Ensuite : ouvrir http://localhost:9001, se connecter avec `admin / admin` et changer le mot de passe.

## 2. Créer le projet dans SonarQube

**Projects → Create Project → Create a local project**

![Créer un projet](screenshots/02-creer-projet.jpg)

Display name et project key : `ms_banque`, branche principale : `main`.

![Nom et clé du projet](screenshots/03-nom-et-cle.jpg)

Méthode d'analyse : **Locally**.

![Méthode d'analyse](screenshots/04-methode-analyse.jpg)

Génération d'un token de projet (`Analyze "ms_banque"`, expiration 30 jours).

![Génération du token](screenshots/05-token.jpg)

> Le token est un secret : il n'apparaît ni dans ce dépôt ni dans les captures.

## 3. Lancer l'analyse avec Maven

Dans le dossier du projet (celui qui contient `pom.xml`) :

```powershell
mvn clean verify sonar:sonar `
  "-Dsonar.projectKey=ms_banque" `
  "-Dsonar.host.url=http://localhost:9001" `
  "-Dsonar.token=<TOKEN>"
```

Maven compile, lance les tests, puis le scanner SonarQube envoie le rapport au serveur : `ANALYSIS SUCCESSFUL` et `BUILD SUCCESS`.

![Analyse Maven réussie](screenshots/06-analyse-maven.png)

## 4. Résultats

### Quality Gate

![Quality Gate Passed](screenshots/07-quality-gate.jpg)

| Mesure | Résultat |
|---|---|
| Quality Gate | **Passed** |
| Lignes de code | 120 |
| Sécurité | 2 issues ouvertes (note D) |
| Fiabilité | 0 issue |
| Maintenabilité | 0 issue |

Le Quality Gate par défaut (*Sonar way*) juge le **nouveau code**. À la première analyse, tout le code sert de référence : le Quality Gate passe même s'il reste des issues dans le code existant.

### Issues

![Issues de sécurité](screenshots/08-issues.jpg)

Les deux issues sont dans `src/main/java/ma/rest/spring/web/CompteController.java`, aux lignes 36 et 43 :

> *Replace this persistent entity with a simple POJO or DTO object.* — Sécurité, gravité **High**, CWE

**Explication :** le contrôleur REST reçoit directement l'entité JPA `Compte` en paramètre. Un client peut alors envoyer dans le JSON des champs qu'il ne devrait pas pouvoir modifier (identifiant, solde…). C'est une faille de type *mass assignment* (CWE-915).

**Correction :** recevoir un DTO qui ne contient que les champs modifiables (par exemple `CompteRequest`), puis le convertir en entité dans le service. Chaque issue représente environ 10 minutes de travail (20 minutes au total).

## 5. Conclusion

SonarQube a analysé automatiquement le projet après le build Maven. Le code ne contient aucun bug ni code smell, mais deux problèmes de sécurité : l'exposition directe d'une entité JPA dans l'API REST. Ce TP montre qu'une analyse statique repère des failles que la compilation et les tests ne voient pas.

## Fichiers du dépôt

- `README.md` : ce compte rendu
- `sonarqube-docker.cmd` / `sonarqube-docker.sh` : lancement de SonarQube avec Docker
- `screenshots/` : captures de chaque étape
