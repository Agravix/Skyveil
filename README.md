<div align="center">

<img src="assets/banner.svg" alt="Skyveil" width="100%"/>

**One-command Telegram MTProto proxy (Fake-TLS) installer**

![Bash](https://img.shields.io/badge/Bash-Script-121011?logo=gnubash&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Powered-2496ED?logo=docker&logoColor=white)
![Telegram](https://img.shields.io/badge/Telegram-MTProto-26A5E4?logo=telegram&logoColor=white)
![License](https://img.shields.io/badge/License-MIT-green)

</div>

---

## ✨ Features

- Full setup on a VPS with **a single command**
- **Custom port** (interactive prompt or CLI flag)
- **Fake-TLS** for better resistance against censorship (built on [mtg v2](https://github.com/9seconds/mtg))
- Automatic Docker install and firewall port opening (ufw / firewalld)
- Auto-generated **connection links** (`tg://` and `https://t.me/`)
- Auto-restart after reboot
- Management commands: `link`, `status`, `restart`, `remove`

## 🚀 Quick Install

Run as root on your server:

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Agravix/Skyveil/main/install.sh)
```

The script asks for the port and Fake-TLS domain (press Enter for defaults).

### Non-interactive install (custom port)

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/Agravix/Skyveil/main/install.sh) -p 8443 -d google.com
```

| Flag | Description | Default |
|------|-------------|---------|
| `-p` | Proxy port | `443` |
| `-d` | Fake-TLS domain | `google.com` |

## 🛠 Management

```bash
S="bash <(curl -fsSL https://raw.githubusercontent.com/Agravix/Skyveil/main/install.sh)"
eval "$S link"      # show the connection link again
eval "$S status"    # proxy status
eval "$S restart"   # restart the proxy
eval "$S remove"    # remove everything
```

## 📲 Connecting

The generated link looks like this:

```
https://t.me/proxy?server=IP&port=PORT&secret=SECRET
```

Tap it on your phone and Telegram will offer to add the proxy.

## ⚠️ Notes

- Supported OS: Ubuntu / Debian / CentOS (root access required).
- If your provider has a cloud firewall, open the chosen TCP port there too.
- Port `443` is usually the best choice unless it is already in use.
- The server needs unrestricted internet access.

## 📄 License

MIT © [Agravix](https://github.com/Agravix)
