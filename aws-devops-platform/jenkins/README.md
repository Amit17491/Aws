# Jenkins setup
1. `docker compose up -d` then open http://localhost:8081 and unlock with
   `docker compose exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword`.
2. Install suggested plugins plus "Pipeline" and "Credentials Binding".
3. Add credentials `aws-creds` (AWS access key) and optionally `ghcr-token`.
4. Install `terraform` and `ansible-lint` on the agent (or use a Docker agent) and
   create a Pipeline job pointing at this repo's `Jenkinsfile`.
