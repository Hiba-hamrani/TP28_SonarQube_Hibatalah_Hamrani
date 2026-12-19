REM TP 28 - SonarQube en local avec Docker (Windows cmd)
docker volume create tp28_sonarqube_data
docker volume create tp28_sonarqube_logs
docker volume create tp28_sonarqube_extensions
docker run -d --name tp28-sonarqube -p 9001:9000 -v tp28_sonarqube_data:/opt/sonarqube/data -v tp28_sonarqube_logs:/opt/sonarqube/logs -v tp28_sonarqube_extensions:/opt/sonarqube/extensions sonarqube:community
docker ps
REM Ouvrir ensuite http://localhost:9001 (admin / admin, puis changer le mot de passe)
