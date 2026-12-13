# Containers in Five Commands

Some labs run their tools in **containers**. You do not need to understand them to use them. This page is everything you need.

## The idea

A container is **an app in a box**. The box holds the app and everything it needs, so it runs the same way on every computer. You start it, use it, and throw it away. Nothing is left behind on your machine except what you chose to keep.

An **image** is the packaged box before it runs. A **container** is a running copy of an image. You can start many containers from one image.

## Where containers run in these labs

Always inside **one Ubuntu VM**, never directly on your Windows or Mac computer. That keeps your real machine clean and avoids Docker Desktop's installer, its licence rules for larger companies, and its Windows quirks.

Use any Ubuntu 24.04 lab VM (the [Linux lab VM](VM%20Cards/Linux%20lab%20VM.md) card builds one).

## Install Docker (once, in the Ubuntu VM)

These are Docker's own steps for Ubuntu. If they have changed, the current version is at <https://docs.docker.com/engine/install/ubuntu/>. Read each command before running it.

```bash
sudo apt update
sudo apt install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo docker run hello-world
```

If `hello-world` prints a welcome message, Docker works. Put `sudo` in front of every `docker` command in these labs. (Adding yourself to the `docker` group saves typing, but that group is effectively root on the VM, so the labs do not ask you to.)

## The five commands

| Command | What it does | Plain meaning |
|---|---|---|
| `sudo docker run <image>` | Start a container from an image | "Open the box" |
| `sudo docker ps` | List running containers (`-a` adds stopped ones) | "What's running?" |
| `sudo docker logs <name>` | Show what a container has printed | "What is it saying?" |
| `sudo docker stop <name>` | Stop a container | "Close the box" |
| `sudo docker rm <name>` | Delete a stopped container | "Throw the box away" |

`<name>` is the name in the last column of `docker ps`, or the first few characters of its ID.

## One more: Compose

Most labs start several containers at once from a file called `compose.yaml`. You never write it; the lab gives it to you. Run these in the lab's folder:

```bash
sudo docker compose up -d      # start everything, in the background
sudo docker compose ps         # see what is running
sudo docker compose logs -f    # watch the output (Ctrl+C to stop watching)
sudo docker compose down       # stop and remove everything
```

## If something goes wrong

- **"permission denied"**: you forgot `sudo`.
- **A port is "already allocated"**: another container or program is using it. `sudo docker ps` shows which; stop that one.
- **It will not start**: `sudo docker logs <name>` almost always says why.
- **Start fresh**: `sudo docker compose down` and then `up -d` again. Containers are disposable by design.
- **Out of disk**: `sudo docker system prune` removes stopped containers and unused images. It asks before deleting.

Containers are for labs only. Do not run them on a machine you care about, and do not pull images you have not been told to use.
