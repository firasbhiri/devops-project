FROM jenkins/jenkins:lts-jdk17
USER root
RUN apt-get update && apt-get install -y docker.io curl git && rm -rf /var/lib/apt/lists/*
USER jenkins
RUN jenkins-plugin-cli --plugins git github workflow-aggregator workflow-multibranch \
    pipeline-stage-view github-branch-source docker-workflow timestamper
