# Run Travlr Express App (Module 2+)

## Description
Start the Travlr Express.js development server for Module 2 and beyond.

## Prerequisites
- Node.js v18+
- npm installed
- Working directory: `/c/Users/andtr/Documents/GitHub/CS-465/travlr`

## Setup (one-time)

```bash
cd travlr
npm install
```

## Launch Server

```bash
npm start
```

Server runs on `http://localhost:3000`

## Key Configuration Notes

### Views Path
The app.js **must** point to the correct views folder:
```javascript
app.set('views', path.join(__dirname, 'app_server', 'views'));
```

NOT `path.join(__dirname, 'views')` — the views are in `app_server/views/`, not at the root.

### Handlebars Partials
Partials are registered from:
```javascript
handlebars.registerPartials(__dirname + '/app_server/views/partials');
```

### Partial Syntax
In Handlebars templates, partials use this syntax:
```handlebars
{{> footer }}
```

**NOT** `{{ > footer }}` (extra space breaks Handlebars parsing)

## Routes to Test

- `http://localhost:3000/` — Home page
- `http://localhost:3000/travel` — Travel page
- `http://localhost:3000/rooms` — Rooms page

## Troubleshooting

**Port 3000 already in use:**
```bash
# Kill the process (Windows PowerShell)
Get-Process -Name "node" | Stop-Process -Force
```

**Views not found error:**
Check that app.js line 14 points to `app_server/views`

**Partials not rendering (blank footer/header):**
Verify files exist in `app_server/views/partials/` and syntax is `{{> partialName }}`

## Stop Server
Press `Ctrl + C` in the terminal
