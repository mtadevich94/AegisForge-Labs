# Getting the Lab Files

Most labs come with files: setup scripts, practice captures, checklists. They live in the **AegisForge-Labs** repository on GitHub. This page shows how to get them onto a lab VM, and how to check you got them intact.

> **Which files do I need?** Open the lab's README. Its Files table lists what is in the lab folder. The setup guide says which VM each script runs on.

## Pick a method

| Method | Best when | Needs |
|---|---|---|
| **A. `git clone`** | The VM already has `git` and internet | `git` |
| **B. Download the ZIP** | Windows VMs, or you don't want to install `git` | A browser, or PowerShell |
| **C. One file at a time** | You only need a single script | `curl` (Linux) or PowerShell (Windows) |

Every lab VM sits on `GielinorNAT` with internet access, so you can download straight onto the VM. You do not have to copy files from your host.

## A. git clone

**Linux (Ubuntu / WATCHTOWER):**

```bash
sudo apt-get update && sudo apt-get install -y git
git clone https://github.com/mtadevich94/AegisForge-Labs.git
cd "AegisForge-Labs/labs"
```

**Linux (AlmaLinux):**

```bash
sudo dnf install -y git
git clone https://github.com/mtadevich94/AegisForge-Labs.git
```

**Windows:** install [Git for Windows](https://git-scm.com/download/win), then in PowerShell:

```powershell
git clone https://github.com/mtadevich94/AegisForge-Labs.git
cd "AegisForge-Labs\labs"
```

The lab folders are under `labs/`, grouped as `Systems Administration`, `Networking`, `Cybersecurity` and `Lab Foundations`. Quote any path with a space in it.

## B. Download the ZIP

**Windows, no git needed.** In PowerShell on the VM:

```powershell
Invoke-WebRequest https://github.com/mtadevich94/AegisForge-Labs/archive/refs/heads/main.zip -OutFile AegisForge-Labs.zip
Expand-Archive AegisForge-Labs.zip -DestinationPath .
cd "AegisForge-Labs-main\labs"
```

Note the folder is `AegisForge-Labs-main` when it comes from the ZIP. Or open the URL in a browser, then right-click the ZIP and choose **Extract All**.

**Linux:**

```bash
sudo apt-get install -y unzip      # on AlmaLinux: sudo dnf install -y unzip
curl -L -o AegisForge-Labs.zip https://github.com/mtadevich94/AegisForge-Labs/archive/refs/heads/main.zip
unzip AegisForge-Labs.zip
cd "AegisForge-Labs-main/labs"
```

## C. One file at a time

Use the raw URL. Spaces in the path become `%20`.

```bash
curl -L -O "https://raw.githubusercontent.com/mtadevich94/AegisForge-Labs/main/labs/01%20Systems%20Administration/Linux%20Labs/Linux%20Administration%20Lab%20Setup%20Bash%20Script.txt"
```

On Windows, use `Invoke-WebRequest <url> -OutFile <name>`.

## Check you got the right files

Labs that ship scripts or captures include a `SHA256SUMS` file in their folder. Linux:

```bash
sha256sum -c SHA256SUMS
```

Windows (one file at a time):

```powershell
Get-FileHash .\Setup-WiresharkLab-WKS01.ps1 -Algorithm SHA256
```

Compare the result with the line for that file in `SHA256SUMS`.

> **If a script's hash doesn't match on Windows.** The recorded hashes for scripts and text files are calculated on the file with Unix (LF) line endings. A `git clone` on Windows may convert line endings, which changes the hash even though the content is the same. The ZIP download keeps the repository's line endings. If a hash differs, try the ZIP copy before assuming something is wrong. Capture files (`.pcap`) are binary and always match.

## Read before you run

Read every script before you run it with `sudo` or as Administrator. Each is plain text and commented. The lab VMs are deliberately weak, so run these only on your isolated lab machines.

## Found a problem?

If a link here is broken or a path doesn't exist, [open an issue](https://github.com/mtadevich94/AegisForge-Labs/issues). The repository layout changes occasionally, and this page is the one place that should always be right.
