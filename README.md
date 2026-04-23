# ProInspect User Manual — GitHub Pages

Sito pubblicato: https://univisionsrl.github.io/ProInspectHelp/

Questo repository è un **mirror in sola pubblicazione** della documentazione utente
di ProInspect. Il contenuto viene generato e mantenuto nel repository Azure DevOps
del progetto principale.

> ⚠️ **Non modificare i file direttamente in questo repository GitHub.**
> Le modifiche andrebbero perse alla pubblicazione successiva.

## Sorgente

I file vivono nel repository Azure DevOps (`Dev.3`), nella cartella:

```
Dev/Applicazioni/ProInspect/ProVision/Help/ProInspect 5.0/UserManual/site/all/html/
```

## Come pubblicare un aggiornamento

Quando la documentazione cambia su `master` del repository Azure DevOps:

### 1. Una sola volta — configurazione iniziale della macchina

Da fare la prima volta su una nuova workstation:

```bash
# Aggiungere il remote GitHub al repo Dev.3
cd /d/Univision/Dev.3
git remote add gh-help https://github.com/univisionsrl/ProInspectHelp.git

# Autenticarsi su GitHub (richiede gh CLI)
# Servono: PAT fine-grained con accesso al repo "ProInspectHelp"
# e permesso "Contents: Read and write"
gh auth login
gh auth setup-git
```

### 2. Ogni volta che si vuole pubblicare

```bash
cd /d/Univision/Dev.3
git checkout master
git pull

git subtree push \
  --prefix="Dev/Applicazioni/ProInspect/ProVision/Help/ProInspect 5.0/UserManual/site/all/html" \
  gh-help main
```

Il comando `subtree push` estrae solo la storia dei commit che hanno toccato la
cartella `html/` e la invia al branch `main` del repo GitHub. È incrementale:
le esecuzioni successive sono molto più rapide della prima.

GitHub Pages ricostruisce il sito automaticamente entro ~1 minuto.

## Selettore di lingua

`index.html` nella root rileva la lingua del browser (via `navigator.language`)
e reindirizza a `en/` o `it/`. La scelta viene memorizzata in `localStorage`.

Per forzare il selettore manuale: aprire `?choose` in coda all'URL, oppure
cancellare la chiave `proinspect.lang` da `localStorage`.

## File speciali

- `.nojekyll` — disabilita Jekyll su GitHub Pages (necessario per mkdocs-material,
  che usa cartelle con prefisso `_` ignorate da Jekyll di default).
- `index.html` — selettore lingua (sopra).

## Risoluzione problemi

**`Permission denied` o `403` durante il push**
Il PAT fine-grained deve avere:
- *Repository access*: include `univisionsrl/ProInspectHelp`
- *Repository permissions* → *Contents*: **Read and write**

**`Updates were rejected (fetch first)`**
Significa che il remote GitHub ha commit non presenti localmente (di solito perché
qualcuno ha modificato i file via web). Le modifiche dirette su GitHub vanno perse:
recuperarle se servono e poi forzare il push:

```bash
git push gh-help <local-sha>:refs/heads/main --force
```

(Sostituire `<local-sha>` con lo SHA del commit di subtree, che il comando
`git subtree push` mostra in output prima dell'errore.)
