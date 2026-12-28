# LocalSend File Transfer & Network Guide

## 1. Official Network Requirements (Do NOT Apply Automatically)
- **Port `53317` TCP** — encrypted HTTPS local REST transfer server
- **Port `53317` UDP** — multicast device discovery (`224.0.0.167`)

When you later enable UFW, allow LocalSend strictly as needed:
```bash
# Example only — NOT run automatically (prefer LAN subnet if desired)
sudo ufw allow 53317/tcp
sudo ufw allow 53317/udp
```
*(Verify Wi-Fi router **AP/Client Isolation** is OFF so phone and laptop can discover each other.)*

## 2. Recommended Security Settings Inside LocalSend
- **Quick Save:** **OFF** *(always require manual confirmation before accepting files!)*
- **Autostart:** **OFF** *(open only when transferring)*

## 3. Quick Transfer Steps
- **Android → Ubuntu:** Install official LocalSend on Android, connect both devices to the **same Wi-Fi**, open LocalSend on both, tap **Send → pick file → select your laptop**, then click **Accept** on Ubuntu.
- **Ubuntu → Android:** Open LocalSend on both, pick **Send → File/Folder → select your phone**, then tap **Accept** on Android.
