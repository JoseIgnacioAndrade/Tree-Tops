# Archivos para mover a mano

Por seguridad, Claude no puede escribir en las carpetas `.github` ni `.vscode` de tu PC. Muévelos tú:

| Desde | Hacia |
|---|---|
| `MOVER-A-MANO\github\workflows\ci.yml` | `.github\workflows\ci.yml` |
| `MOVER-A-MANO\github\pull_request_template.md` | `.github\pull_request_template.md` |
| `MOVER-A-MANO\vscode\extensions.json` | `.vscode\extensions.json` |

En PowerShell, desde la carpeta del proyecto:

```powershell
New-Item -ItemType Directory -Force .github\workflows, .vscode | Out-Null
Move-Item MOVER-A-MANO\github\workflows\ci.yml .github\workflows\
Move-Item MOVER-A-MANO\github\pull_request_template.md .github\
Move-Item MOVER-A-MANO\vscode\extensions.json .vscode\
Remove-Item MOVER-A-MANO -Recurse
```

Hazlo **antes** de ejecutar `scripts\setup.ps1`, para que entren en el primer commit.
