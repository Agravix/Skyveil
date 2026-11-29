<div align="center">

<img src="assets/banner.svg" alt="Skyveil" width="100%"/>

<br/>

![Bash](https://img.shields.io/badge/Bash-Script-4EAA25?style=for-the-badge&logo=gnubash&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Powered-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Telegram](https://img.shields.io/badge/Telegram-MTProto-26A5E4?style=for-the-badge&logo=telegram&logoColor=white)
![Fake-TLS](https://img.shields.io/badge/Fake--TLS-Enabled-8B5CF6?style=for-the-badge&logo=letsencrypt&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-F472B6?style=for-the-badge)

### ⚡ Deploy a fast, hard-to-detect Telegram proxy in under a minute

[**🚀 Quick Install**](#-quick-install) · [**✨ Features**](#-features) · [**🛠 Management**](#-management) · [**❓ FAQ**](#-faq)

</div>

<br/>

## ✨ Features

| | Feature | Details |
|:-:|---|---|
| 🚀 | **One command** | Full setup on any fresh VPS, no manual config |
| 🎯 | **Custom port** | Choose it interactively or with `-p` |
| 🕶 | **Fake-TLS** | Traffic looks like normal HTTPS to a domain you pick |
| 🐳 | **Docker based** | Clean, isolated, easy to update or remove |
| 🔥 | **Auto firewall** | Opens the port on `ufw` / `firewalld` for you |
| 🔗 | **Ready links** | Prints `tg://` and `https://t.me/` links instantly |
| ♻️ | **Survives reboot** | Container restarts automatically |
| 🎨 | **Beautiful CLI** | Colors, spinners, step progress and a summary card |

<br/>

## 🚀 Quick Install

Run as **root** on your server:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Agravix/Skyveil/main/install.sh)
```

The installer asks for a **port** and a **Fake-TLS domain** (press <kbd>Enter</kbd> for defaults).

### ⚙️ Non-interactive (custom port)

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Agravix/Skyveil/main/install.sh) -p 8443 -d google.com
```

| Flag | Description | Default |
|:-:|---|:-:|
| `-p` | Proxy port (1–65535) | `443` |
| `-d` | Fake-TLS domain | `google.com` |

<br/>

## 🖥 What you'll see

```text
[1/6] Settings
  ✔ Port 443  •  Domain google.com
[2/6] Docker
  ✔ Docker already installed
[3/6] Preparing port
  ✔ Port 443 is free
[4/6] Downloading & generating secret
  ✔ Pulling mtg image
  ✔ Secret generated
[5/6] Starting proxy
  ✔ Launching container
[6/6] Firewall
  ✔ ufw: opened TCP 443

  ╭──────────────────────────────────────────────╮
  │   ✅  Your proxy is ready                    │
  ╰──────────────────────────────────────────────╯
  Server  203.0.113.10
  Port    443
  Tap to connect:
  https://t.me/proxy?server=203.0.113.10&port=443&secret=ee...
```

<br/>

## 🧠 How it works

```mermaid
flowchart LR
    A[📱 Telegram app] -->|Fake-TLS looks like HTTPS| B[🛡 Skyveil proxy<br/>mtg in Docker]
    B -->|MTProto| C[✈️ Telegram servers]
```

<br/>

## 🛠 Management

```bash
S="bash <(curl -fsSL https://raw.githubusercontent.com/Agravix/Skyveil/main/install.sh)"

eval "$S link"      # 🔗 show the connection link again
eval "$S status"    # 📊 proxy status
eval "$S restart"   # 🔄 restart the proxy
eval "$S remove"    # 🗑 remove everything
```

<br/>

## 📲 Connecting

Open the generated link on your phone and Telegram will offer to add the proxy:

```text
https://t.me/proxy?server=IP&port=PORT&secret=SECRET
```

<br/>

## ❓ FAQ

<details>
<summary><b>Which port should I use?</b></summary>
<br/>
Port <code>443</code> is usually best because it blends in with normal HTTPS. If it is taken, use any free port such as <code>8443</code>.
</details>

<details>
<summary><b>The link doesn't connect. What should I check?</b></summary>
<br/>
Open the TCP port in your provider's cloud firewall (not only on the server), and make sure the server has unrestricted internet access.
</details>

<details>
<summary><b>How do I change the port later?</b></summary>
<br/>
Just run the installer again with a new <code>-p</code> value. It replaces the old container.
</details>

<details>
<summary><b>Supported systems?</b></summary>
<br/>
Ubuntu, Debian and CentOS with root access.
</details>

<br/>

<div align="center">

**MIT License** · Made with 💜 by [Agravix](https://github.com/Agravix)

⭐ Star the repo if Skyveil helped you

</div>
