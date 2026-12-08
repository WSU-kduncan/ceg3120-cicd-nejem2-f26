
# Continuous Integration Project Overview

## Project Goal

The goal of this project is to create an automated Continuous Integration (CI) process that builds and publishes Docker container images to Docker Hub. When I make changes to my website, commit the changes, and push a new semantic version tag to GitHub, GitHub Actions automatically builds a new Docker image and publishes it to my Docker Hub repository.

This process makes it possible to maintain multiple versions of my website and use an older version if I need to roll back.

## Tools Used

- **Visual Studio Code:** Used to edit the website files, Dockerfile, GitHub Actions workflow, and project documentation.
- **Git:** Used for version control, saving changes, creating commits, and creating semantic version tags.
- **GitHub:** Stores my project repository and triggers GitHub Actions when I push a version tag.
- **GitHub Actions:** Automates the process of building and publishing Docker images.
- **Docker:** Used to build container images and run the website in containers.
- **Docker Hub:** Stores the published Docker images and their different version tags.
- **Docker Metadata Action:** Generates image tags such as `latest`, `1`, and `1.1`.
- **Docker Buildx:** Provides the build environment used by the GitHub Actions workflow.

## Continuous Integration Process Diagram

This diagram shows the steps I follow to update my website and publish a new Docker image using GitHub Actions.

```mermaid
flowchart TD
    A["making changes<br/>to website files"]
    B["Commit and push changes<br/>to GitHub"]
    C["Create a version tag<br/>Example: v1.1.0"]
    D["Push tag to GitHub"]
    E["GitHub Actions workflow starts"]
    F["Check out project files"]
    G["Log in to Docker Hub"]
    H["Generate Docker image tags"]
    I["Build the Docker image"]
    J["Push image to Docker Hub"]
    K["Image available in tech-hub repository"]

    A --> B --> C --> D --> E
    E --> F --> G --> H --> I --> J --> K

    K --> L["latest"]
    K --> M["1"]
    K --> N["1.1"]

    O["Older version 1.0 stays available<br/>for rollback"]

    K --> O

    B -. "A regular code push does not<br/>trigger this workflow" .-> P["Workflow only runs<br/>when a version tag is pushed"]

    classDef process fill:#eef3f8,stroke:#536b82,color:#172b3a
    classDef result fill:#e8f2eb,stroke:#527b5c,color:#183c23
    classDef note fill:#fff5df,stroke:#a88743,color:#59451d

    class A,B,C,D,E,F,G,H,I,J process
    class K,L,M,N result
    class O,P note
```
## Deployment Architecture Project 7 

The diagram below shows how GitHub Actions, Docker Hub, GitHub Webhooks, and the EC2 instance work together to automatically deploy the website.

```mermaid
flowchart TD
    A[Developer pushes version tag] --> B[GitHub Actions]
    B --> C[Build Docker Image]
    C --> D[Push Image to Docker Hub]
    D --> E[GitHub Workflow Run Completed]
    E --> F[GitHub Webhook]
    F --> G[EC2 Webhook Listener]
    G --> H[Validate HMAC Signature]
    H --> I[Run refresh.sh]
    I --> J[Pull Latest Docker Image]
    J --> K[Replace Running Container]
    K --> L[Updated Website]
```

## Project Status

The project is working as expected. I successfully published two versions of my website using Git tags:

- `v1.0.0`: Original Tech Hub website.
- `v1.1.0`: Updated Tech Hub website with a new release banner.

I verified that both versions can be downloaded from Docker Hub and run in separate containers. The older version remains available for rollback.

# Project 6 – Continuous Integration and Semantic Versioning

## 1. Generating Git Tags

Git tags identify specific commits as releases. I used semantic versioning to organize my releases.

Semantic versioning follows this format:

`MAJOR.MINOR.PATCH`

- **Major:** Used for major or breaking changes.
- **Minor:** Used when adding new features.
- **Patch:** Used for bug fixes.

### Viewing Existing Tags

To see all tags in my Git repository, I used:

```powershell
git tag
```

### Creating a Tag

To create an annotated tag for a release, I used:

```powershell
git tag -a v1.0.0 -m "Release version 1.0.0"
```

For my second release, I used:

```powershell
git tag -a v1.1.0 -m "Release version 1.1.0"
```

### Pushing Tags to GitHub

To upload a tag to GitHub and trigger the workflow, I used:

```powershell
git push origin v1.0.0
```

For the second release:

```powershell
git push origin v1.1.0
```

## 2. Semantic Versioning Container Images with GitHub Actions

I modified my `docker-publish.yml` workflow to use Git tags instead of running whenever code is pushed to the main branch.

### Workflow Trigger

The workflow uses the following trigger:

```yaml
on:
  push:
    tags:
      - 'v*.*.*'
```

This means the workflow runs whenever a version tag matching this pattern is pushed to GitHub, such as `v1.0.0` or `v1.1.0`. It does not run on ordinary code pushes.

### Workflow Steps

The workflow performs these tasks:

1. Checks out the GitHub repository using `actions/checkout`.
2. Logs in to Docker Hub using the `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN` repository secrets.
3. Sets up Docker Buildx.
4. Uses `docker/metadata-action` to generate Docker image tags from the Git version.
5. Uses `docker/build-push-action` to build the Docker image and publish it to Docker Hub.

### Generated Docker Image Tags

The metadata action generates three tags:

- `latest` – Always points to the newest release.
- `1` – Represents the major version.
- `1.0` – Represents the major and minor version.

For example, version `v1.1.0` generates `latest`, `1`, and `1.1`.

### Values to Update for Another Repository

If this workflow is used in another project, these values may need to be changed:

- **Docker Hub repository:** Update the image name in the `images` setting and the Docker image repository name.
- **GitHub secrets:** Create `DOCKERHUB_USERNAME` and `DOCKERHUB_TOKEN` in the new GitHub repository.
- **Build context:** Update `context: .` if the Dockerfile or application files are located somewhere else.
- **Workflow trigger:** I Changed the tag pattern if a different version naming format is used.

The Docker Hub username and repository name must match the actual Docker Hub account and repository.

### Workflow File

[View my Docker Publish Workflow](https://github.com/JawadNJ/ceg3120-cicd-Nejem-f26/blob/main/.github/workflows/docker-publish.yml)

## 3. Testing and Validating

### Testing GitHub Actions

I tested the workflow by pushing version tags to GitHub. I checked the Actions tab and confirmed that both releases completed successfully with a green check mark.

### Verifying Docker Hub Tags

I checked my Docker Hub repository and confirmed that the following tags were published:

- `latest`
- `1`
- `1.0`
- `1.1`

### Testing the Docker Images

I pulled both released versions from Docker Hub:

```powershell
docker pull jojonij/tech-hub:1.0
docker pull jojonij/tech-hub:1.1
```

I then ran each version in a separate container:

```powershell
docker run -d -p 8081:80 --name tech-hub-v1 jojonij/tech-hub:1.0

docker run -d -p 8082:80 --name tech-hub-v1-1 jojonij/tech-hub:1.1
```

I opened both websites in my browser:

- Version 1.0: `http://localhost:8081`
- Version 1.1: `http://localhost:8082`

I confirmed that version 1.0 displayed the original website and version 1.1 displayed the updated website with the new release banner.

This demonstrated that older Docker image versions remain available and can be used for rollback.

### Docker Hub Repository

[View my Docker Hub Repository](https://hub.docker.com/repository/docker/jojonij/tech-hub/general)

## 4. Screenshots and Evidence

The following screenshots are saved in the `images/screenshots/` directory:

- `version-1.0.png` – Original website running with Docker image version 1.0.
- `version-1.1.png` – Updated website running with Docker image version 1.1.
- `dockerhub-version-tags.png` – Docker Hub showing the published version tags.
- `github-version-1.1.png` – Successful GitHub Actions workflow for version 1.1.0.

These screenshots provide evidence that the workflow successfully builds, publishes, and maintains multiple versions of my Docker image.

## Project 7 contents 

### EC2 Network Configuration

I use an Elastic IP address for my EC2 instance to provide a consistent public IP address. This is important because GitHub needs a fixed destination address to send webhook notifications to my application server. I also configure the security group to allow only the required network traffic for SSH, the website, and the webhook listener.

### The purpose of the script

- Pull the newest Docker image from Docker Hub.
- Stop the currently running website container.
- Remove the old container.
- Start a new container using the updated image.
- Keep the container configured to restart automatically.

### what happens after running the dployment command

```./deployment/refresh.sh```

### what happens after running the command
- Docker checks Docker Hub for the latest image.
- The existing tech-hub container is stopped and removed.
- A new container is created using the latest image.
- The script prints:
```Deployment completed successfully!```

## installing the webhook listener

I installed adnanh/webhook on my Ubuntu EC2 instance using Ubuntu's package manager. This software allows my EC2 instance to receive HTTP webhook notifications and execute scripts when specific conditions are met. I verified the installation using the which webhook and webhook -help commands.

## Webhook Listener Setup
I installed adnanh/webhook version 2.8.0 on my EC2 instance. I created a hook definition that listens for GitHub webhook requests and validates the request using an HMAC-SHA256 secret.
I also configured a systemd service so the webhook listener starts automatically when the EC2 instance boots. I verified that the service is active and that port 9000 is listening for incoming requests.

## the workflow now works from end to end: 
- You push a version tag (v1.2.0) to GitHub
- GitHub Actions builds and publishes the Docker image to Docker Hub.
- GitHub sends a workflow_run.completed event.
- EC2 receives the webhook and validates the HMAC signature.
- The github-deploy hook runs refresh.sh.
- The old container is replaced with the latest Docker image.

## Webhook Security Testing
I tested the webhook using a request with an invalid HMAC-SHA256 signature. The webhook rejected the request because the signature did not pass validation. I checked the webhook logs and confirmed that an error occurred while evaluating the hook rules.

I also compared the Docker container ID before and after the test. The ID remained unchanged, confirming that the deployment script was not executed and the running container was not replaced.

## Useful Commands Reference

 I used The following commands during Project 7 to configure the EC2 instance, manage Docker containers, set up the webhook listener, and test automated deployment.

 ### 1. System and package managment 
 | Command | Purpose |
|---|---|
| `docker ps` | Lists running containers. |
| `docker images` | Lists Docker images. |
| `docker pull` | Downloads an image from Docker Hub. |
| `sudo apt update` |Updates the package lists.|
| `sudo apt install webhook -y` | Installs the webhook listener. |
| `which webhook` | Finds the webhook executable. |
| `webhook -version` | Displays the webhook version. |
| `webhook -help` | Displays available options. |

### 2. Docker Commands

| Command | Purpose |
|---|---|
| `docker --version` | Checks Docker version. |
| `docker ps` | Lists running containers. |
| `docker ps -a` | Lists all containers. |
| `docker images` | Lists Docker images. |
| `docker pull jojonij/tech-hub:latest` | Downloads the latest image. |
| `docker inspect tech-hub` | Displays container information. |
| `docker inspect --format '{{.Id}}' tech-hub` | Displays the container ID. |
| `docker inspect --format '{{.HostConfig.RestartPolicy.Name}}' tech-hub` | Checks the restart policy. |
| `docker logs tech-hub` | Displays container logs. |
| `curl http://localhost` | Tests the website locally. |

### 4. Webhook and Service Commands

| Command | Purpose |
|---|---|
| `sudo cp deployment/webhook.service /etc/systemd/system/webhook.service` | Copies the service file. |
| `sudo systemctl daemon-reload` | Reloads systemd configuration. |
| `sudo systemctl enable webhook` | Enables the service at startup. |
| `sudo systemctl start webhook` | Starts the webhook service. |
| `sudo systemctl status webhook` | Checks service status. |

### 7. Important Project Files

| File | Purpose |
|---|---|
| `deployment/refresh.sh` | Pulls the latest image and replaces the running container. |
| `deployment/hooks.json.tmpl` | Defines the webhook and validates requests. |
| `deployment/webhook.service` | Configures the webhook listener as a systemd service. |
| `/etc/webhook.env` | Stores the webhook secret on EC2. |
| `.github/workflows/docker-publish.yml` | Builds and publishes Docker images to Docker Hub. |


# Resources

The following resources helped me complete this project:

- GitHub Actions Documentation: Used to understand how GitHub Actions workflows are configured and executed.

- Docker Metadata Action: Used to generate semantic version tags for Docker images.

- Docker Manage Tags and Labels: Used to understand how to build and publish Docker images with multiple tags.

- Semantic Versioning: Used to understand major, minor, and patch version numbers.

- **adnanh/webhook GitHub Repository:** https://github.com/adnanh/webhook

- **Ubuntu Documentation:** https://documentation.ubuntu.com/

## Troubleshooting section

- While doing the live demo I encoutered and error where the webhook logs are not going through and its giving me an error messege so when I make a chnage to website everything seem to work but its not updated after checking the hooks file I have changed the name from .tmpl to just .json I there was quotes on line 11 that was causeing the error I deleted them and then ran the image again and it worked.

### What is getenv

- Getenv is used to retrieve environment variables from the operating system. In my project, it allows the webhook to access the GitHub webhook secret without hardcoding it into the configuration file. This helps protect sensitive information and allows the webhook to verify incoming requests.

## Generative AI Assistance

I used OpenAI ChatGPT to help understand the project requirements and complete the implementation.

Some of the prompts I used included:

- "Explain what each section of the GitHub Actions YAML file does."
- "Help me troubleshoot the Docker username and password required error."
- "Explain how to use Git tags for semantic versioning."

- researching the getenv command and what it does, because it was used in the script file and it was in the provided repo that the proffesor gave us 

ChatGPT was used for explanations, troubleshooting, workflow guidance, and documentation assistance. I performed the project setup, ran the commands, tested the Docker containers, and verified the published images myself.