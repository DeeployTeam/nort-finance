# Nort Finance — site institucional

Site institucional estático da Nort Finance (inteligência financeira para PMEs). Um único `index.html` autocontido — sem build step, sem framework, sem `package.json`. Fontes embutidas em base64 no próprio `<style>`; o arquivo fica com ~650KB por causa disso, então **não leia o arquivo inteiro de uma vez** — use `grep`/`sed -n` para achar a seção certa antes de editar.

## Trabalho em dupla (Claude + Codex)

Este projeto é construído por dois agentes diferentes (Claude Code e Codex), no mesmo repositório, alternando quem mexe em quê. Regra de ouro: **nunca perder o trabalho do outro agente.**

- **Antes de começar qualquer tarefa**, rode `git status` e `git log --oneline -10` — o outro agente pode ter commitado algo desde a última vez que você (ou a sessão anterior) tocou neste repo. Não assuma que o estado que você lembra ainda é o atual.
- **Ao terminar uma tarefa, sempre commit** (e avise o usuário / peça pra enviar ao GitHub). Não deixe mudanças penduradas sem commit no fim de uma sessão — a próxima sessão (do mesmo agente ou do outro) não vai ver esse trabalho.
- **Nunca use comandos destrutivos sem checar `git status` antes**: `git reset --hard`, `git checkout -- .`, `git clean -f`, force-push. Se encontrar mudanças não commitadas ou uma branch inesperada, trate como trabalho em progresso do outro agente — não descarte, pergunte ou faça stash.
- `main` é a branch única compartilhada onde os dois trabalham. Evite branches de feature de vida longa que divergem muito — prefira histórico que dá pra integrar com fast-forward.
- Configs locais de cada ferramenta (`.claude/`, `.openai/`) ficam fora do controle de versão (já no `.gitignore`) — não commitar isso.
- Se as convenções abaixo mudarem, atualize este arquivo (e o `CLAUDE.md`, se existir) no mesmo commit da mudança, pra os dois agentes ficarem sincronizados.

## Convenções do site (leia antes de mexer no CSS/JS)

- **Paleta**: nomes das variáveis CSS enganam — `--navy-950/900/800` (`#1c1a18`/`#433e3a`/`#56504a`) são charcoal quente, não azul-marinho. `--gold-500/300/700` e `--turquoise-500/300` resolvem pra praticamente a mesma família ciano-teal (matiz ~181°, ex. `#00cace`) — não é dourado literal. Ao adicionar qualquer cor nova (inclusive em imagens), alinhe a esse matiz ~181° pra reforçar que é a mesma origem visual da logo.
- **Tema claro/escuro**: controlado por `data-theme` no `<html>` + `prefers-color-scheme`, com fallback salvo em `localStorage('nort-theme')`.
- **Hierarquia de timing de animação** (não usar duração solta, usar os tokens):
  - `--dur-micro` (180ms) — resposta a hover/clique, feedback imediato.
  - `--dur-meso` (420ms) — movimento deliberado (ex. botões magnéticos).
  - `--dur-macro` (760ms) — entradas/reveals de seção.
  - Easings: `--motion-ease` (padrão) e `--motion-snap`.
- **i18n**: dicionário JS (pt/es/en) perto do fim do arquivo, aplicado via `data-i18n` / `data-i18n-html` / `data-i18n-aria` + `applyLanguage()`. Qualquer texto novo em português no HTML precisa ter a chave espelhada nos 3 idiomas no dicionário, senão fica sem tradução (ou pior, o texto padrão em PT nunca é sobrescrito e vira bug silencioso).
- **Nomenclatura da IA**: toda menção à inteligência artificial do produto no conteúdo (PT/ES/EN) usa o nome próprio **"Nort.IA"** — não traduzir pra "Nort.AI" em inglês, não abreviar de volta pra "IA"/"AI" solto.
- **Avatar Nort.IA**: `assets/nort-ia/avatar-open.png` + `avatar-closed.png`, cores já alinhadas à paleta. Máquina de estado em JS (não CSS) perto do markup do hero — pisca com hover ou clique, sempre volta sozinha pro estado aberto.
- **Scroll suave**: Lenis self-hosted em `scripts/lenis.min.js` (sem CDN) — mesmo padrão de auto-suficiência das fontes embutidas.

## Validar antes de commitar

Não existe test suite. Antes de commitar mudanças em `index.html`, rode pelo menos:

```bash
# sintaxe de todo bloco <script>
node -e "
const fs = require('fs');
const html = fs.readFileSync('index.html', 'utf8');
const matches = [...html.matchAll(/<script([^>]*)>([\s\S]*?)<\/script>/g)];
let ok = true;
matches.forEach((m, i) => {
  const attrs = m[1] || '';
  const s = m[2];
  if (!s.trim()) return;
  if (/type\s*=\s*[\"']application\/ld\+json[\"']/.test(attrs)) return;
  try { new Function(s); } catch (e) { ok = false; console.log('Script', i, 'ERROR:', e.message); }
});
console.log('total scripts:', matches.length, 'all ok:', ok);
"

# chaves do CSS balanceadas
python3 -c "
import re
s = open('index.html', encoding='utf-8').read()
css = re.search(r'<style>(.*)</style>', s, re.S).group(1)
print('braces open/close:', css.count('{'), css.count('}'))
"
```
