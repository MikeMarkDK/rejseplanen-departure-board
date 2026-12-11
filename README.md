# Rejseplanen Departure Board (Bus & Letbane)

A lightweight, zero-dependency, dark-mode public transport departure board powered by the **Rejseplanen API** (Denmark). Designed for Raspberry Pi kiosks and local network displays, featuring automatic mobile responsiveness and built-in API quota protection.

## Preview

| Kiosk / Display View | Web / Desktop View |
| :---: | :---: |
| ![Kiosk Display](assets/001.jpg) | ![Desktop Screenshot](assets/002.jpg) |

## Architecture Overview

### Option A: Server Proxy (`server-proxy/`) — Recommended
A central Linux host (e.g., Alpine Linux LXC or Debian) fetches the JSON payload once per minute via Cron and serves it statically via Nginx. Any number of screens in the local network can read the board without multiplying API calls or exposing your API token.

```text
+-------------------+       Cron (1/min, Mon-Fri 08-17)       +----------------------+
|  Rejseplanen API  | <-------------------------------------- |  rejseplanen.sh      |
|  (departureBoard) | --------------------------------------> |  (writes JSON file)  |
+-------------------+           rozklad.json                  +----------------------+
                                                                         |
                                                                         v
+-------------------+       HTTP GET /rozklad.json            +----------------------+
|  Kiosk / Browser  | <-------------------------------------- |  Nginx Web Server    |
|  (Local Network)  | --------------------------------------> |  /var/www/html/      |
+-------------------+       HTTP GET /index.html              +----------------------+
```

### Option B: Standalone Kiosk (`standalone-kiosk/`)
The browser queries the Rejseplanen API directly from client-side JavaScript. Best suited for a single standalone screen or quick local testing without setting up a web server.

```text
+-------------------+       HTTPS GET /api/departureBoard     +----------------------+
|  Rejseplanen API  | <-------------------------------------- |  Kiosk / Browser     |
|  (departureBoard) | --------------------------------------> |  (index.html + JS)   |
+-------------------+           JSON Response                 +----------------------+
```

---

## Comparison

| Feature | Option A: `server-proxy` | Option B: `standalone-kiosk` |
| :--- | :--- | :--- |
| **API Usage** | Constant (~540 requests/day regardless of screen count) | Scales linearly with each open browser/screen |
| **Token Security** | Stored server-side in `rejseplanen.sh` | Exposed in client-side `index.html` / URL |
| **Network Resilience** | Serves last cached `rozklad.json` during brief WAN drops | Fails immediately if internet connection drops |
| **Best For** | Multi-screen setups, shared office/school displays | Single Raspberry Pi display, quick testing |

---

## Prerequisites

1. Request a free API token (`accessId`) from [Rejseplanen Help / Labs](https://help.rejseplanen.dk/).
2. Look up your numeric stop ID (`STOP_ID`, e.g. `860150901`) via the Rejseplanen `location.name` endpoint.

---

## Installation — Option A: Server Proxy (Alpine Linux / Debian)

1. **Install Nginx and cURL** (Alpine Linux example):
   ```sh
   apk add nginx curl
   rc-update add nginx default
   service nginx start
   ```

2. **Copy project files to the server:**
   - Place `server-proxy/index.html` in `/var/www/html/index.html`
   - Place `server-proxy/rejseplanen.sh` in `/root/rejseplanen.sh`

3. **Configure your credentials:**
   Edit `/root/rejseplanen.sh` and replace `TOKEN` and `STOP_ID` with your actual API key and stop ID, then set executable permissions and run an initial fetch:
   ```sh
   chmod +x /root/rejseplanen.sh
   /root/rejseplanen.sh
   ```

4. **Configure Cron (runs every minute on weekdays between 08:00 and 16:59):**
   ```sh
   crontab -e
   ```
   Add the following line:
   ```cron
   * 8-16 * * 1-5 /root/rejseplanen.sh >/dev/null 2>&1
   ```

5. **Open the board:**
   Navigate to `http://<SERVER_IP>/index.html` from any browser on your network.

---

## Installation — Option B: Standalone & Raspberry Pi Kiosk

1. **Configure `standalone-kiosk/index.html`:**
   Open the file and replace `TOKEN` and `STOP_ID` in the configuration block at the top of `<script>`:
   ```javascript
   var ACCESS_ID = 'TOKEN';
   var STOP_ID = 'STOP_ID';
   ```
   *(Optional: You can also pass the token via query string without modifying the file: `index.html?accessId=YOUR_TOKEN`).*

2. **Set up Raspberry Pi OS Lite with Sway & Chromium:**
   ```sh
   sudo apt update && sudo apt install -y sway chromium
   mkdir -p ~/.config/sway ~/web
   ```
   - Copy `standalone-kiosk/index.html` to `~/web/index.html`
   - Copy `standalone-kiosk/sway-config` to `~/.config/sway/config`
   - Adjust screen orientation (`output * transform 270`) and the target URL (`file:///home/pi/web/index.html` or `http://<SERVER_IP>/index.html`) inside `~/.config/sway/config`.

---

## Customization

- **Stop Title Banner:** Edit the text inside `<div class="value">...</div>` under `.stopbar` in `index.html`.
- **Active Schedule & Row Limit:** Modify `ACTIVE_FROM`, `ACTIVE_TO`, and `MAX_ROWS` in the `<script>` section to match your operating hours and screen height.

---

## License

This project is licensed under the **Non-Commercial Attribution License 1.0** — see the [LICENSE](LICENSE) file for details.

- **Allowed:** Personal, educational, and internal non-profit use and modification, provided clear attribution to the original author (**Michal Markiewicz**) is retained.
- **Prohibited:** Selling the software as a standalone product, bundling it into commercial offerings, or any commercial use without prior written permission.