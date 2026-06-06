# Jenkins setup

How the deploy works: Jenkins builds the Docker image, pushes it to ECR tagged
with the git SHA (and `latest`), then calls `StartInstanceRefresh` on the ASG.
The refresh rolls instances one batch at a time; each new instance runs the
user-data script, pulls `:latest` from ECR, and registers with the ALB target
group. Old instances drain and terminate only once new ones are healthy. That
gives you a zero-downtime rolling deploy without any extra deploy tooling.

## 1. Run Jenkins (quick start with Docker)

```bash
docker run -d --name jenkins \
  -p 8080:8080 -p 50000:50000 \
  -v jenkins_home:/var/jenkins_home \
  -v /var/run/docker.sock:/var/run/docker.sock \
  jenkins/jenkins:lts

# initial admin password:
docker exec jenkins cat /var/jenkins_home/secrets/initialAdminPassword
```

The Docker socket mount lets Jenkins build images. The agent also needs the
`docker` CLI and `awscli` available — bake them into a custom Jenkins image or
install on the host agent.

## 2. Install plugins

- Pipeline
- Git
- Docker Pipeline
- **AWS Credentials** + **Pipeline: AWS Steps**

## 3. Add AWS credentials

Manage Jenkins -> Credentials -> add **AWS Credentials**:
- ID: `aws-deployer`
- Access key / secret: from the `prodapp-jenkins-deployer` IAM user Terraform
  created. Generate keys with:

```bash
aws iam create-access-key --user-name prodapp-prod-jenkins-deployer
```

(In a real environment, attach an IAM role to the Jenkins EC2 host instead of
storing long-lived keys.)

## 4. Create the pipeline job

- New Item -> Pipeline
- Pipeline -> "Pipeline script from SCM" -> Git -> your repo URL
- Script Path: `jenkins/Jenkinsfile`
- Edit the `ACCOUNT_ID`, `AWS_REGION`, `ASG_NAME` env vars at the top of the
  Jenkinsfile to match your `terraform output`.

## 5. Trigger on push

Add a GitHub webhook to `http://<jenkins-host>:8080/github-webhook/`, or enable
"Poll SCM" / "GitHub hook trigger" in the job config.
