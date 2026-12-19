#!/bin/sh
# TP 28 - SonarQube en local avec Docker (Linux / Mac / Git Bash)
docker volume create tp28_sonarqube_data
docker volume create tp28_sonarqube_logs
docker volume create tp28_sonarqube_extensions
docker run -d --name tp28-sonarqube -p 9001:9000 \
  -v tp28_sonarqube_data:/opt/sonarqube/data \
  -v tp28_sonarqube_logs:/opt/sonarqube/logs \
  -v tp28_sonarqube_extensions:/opt/sonarqube/extensions \
  sonarqube:community
docker ps
# Sous Linux, si SonarQube s'arrête au démarrage : sudo sysctl -w vm.max_map_count=524288
