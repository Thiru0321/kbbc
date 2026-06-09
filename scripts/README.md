# Scripts

## Download Figma header icons

`download_figma_header_icons.py` downloads the home header icons (menu, location, notification) from the Club App 2.5–3.0 Figma file and saves them as SVG in `assets/images/icons/header/`.

### Prerequisites

- Python 3.6+
- A Figma [personal access token](https://www.figma.com/developers/api#access-tokens) with read access to the file

### Usage

From the **wtlc** directory:

```bash
export FIGMA_ACCESS_TOKEN=your_token_here
python3 scripts/download_figma_header_icons.py
```

Or in one line:

```bash
FIGMA_ACCESS_TOKEN=your_token_here python3 scripts/download_figma_header_icons.py
```

### Figma source

- File: [Club App 2.5–3.0](https://www.figma.com/design/e4xDnPQbUtuC2z1RLI7QAt/Club-App-2.5---3.0?node-id=2252-3039)
- Node: home header frame (`2252:3039`)

Output files are named from the Figma layer names (e.g. `Menu.svg`, `Location.svg`, `Notification.svg`) and written to `assets/images/icons/header/`.
