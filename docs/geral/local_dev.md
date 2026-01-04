# Guia rápido: como rodar o projeto localmente (passo-a-passo) ✅

Este guia explica, passo a passo, como executar os serviços do backend localmente e como rodar os testes. Está escrito para um desenvolvedor júnior — siga exatamente os comandos para não ter problemas.

---

## 1) Pré-requisitos

- Git instalado
- Python 3.11 instalado
- Docker e Docker Compose instalados (versão compatível com Compose V2)
- AWS CLI configurado (somente se for usar scripts de upload/infra)

Obs: os comandos abaixo trazem exemplos para **Windows PowerShell** e **Bash (Linux/Mac)** quando aplicável.

---

## 2) Clonar o repositório

1) Abra um terminal e clone o repositório:

```powershell
git clone <repo-url>
cd Finely
```

Substitua `<repo-url>` pelo endereço do seu repositório.

---

## 3) Variáveis de ambiente (dev)

1) Copie o arquivo de exemplo de env para `.env` (opcional, local dev):

```powershell
copy .\backend\auth\.env.example .\backend\auth\.env
```

2) Edite `.env` e defina um valor de `JWT_SECRET`. Exemplo:

```
JWT_SECRET=dev-secret
```

> Nota: o Docker Compose já define `JWT_SECRET=dev-secret` para o serviço auth por conveniência, mas manter `.env` facilita executar o serviço local sem Docker.

---

## 4) Rodando com Docker Compose (recomendado)

Este é o modo mais simples para puxar todo o backend e testar integrações entre serviços.

1) Subir toda a stack (vai construir imagens e expor portas):

```bash
# Linux / Mac
docker compose up --build

# Windows PowerShell (mesmo comando):
docker compose up --build
```

2) Ver os serviços rodando (ex.: abrir no navegador ou usar cURL):

- Auth: http://localhost:8000/health
- Accounts: http://localhost:8001/health
- Transactions: http://localhost:8002/health
- Imports: http://localhost:8003/health
- Reports: http://localhost:8004/health

3) Trazer os serviços para background:

```bash
docker compose up -d --build
```

4) Parar a stack:

```bash
docker compose down
```

5) Rodar apenas um serviço (ex.: somente auth) para acelerar:

```bash
docker compose up --build auth
```

6) Executar um comando dentro do container (ex.: rodar testes):

```bash
# Executa pytest dentro do serviço 'auth'
docker compose run --rm auth pytest backend/auth/tests/test_auth.py -q
```

---

## 5) Rodando localmente (sem Docker) — executar um único serviço

Se preferir rodar apenas um serviço (útil em debug), siga estes passos.

1) Criar e ativar virtualenv (Windows PowerShell):

```powershell
python -m venv .venv
. .\.venv\Scripts\Activate.ps1
```

(Bash / Mac):

```bash
python -m venv .venv
source .venv/bin/activate
```

2) Instalar dependências do serviço (ex.: auth):

```powershell
pip install -r backend/auth/requirements.txt
```

3) Rodar o serviço com Uvicorn (autorreload):

```powershell
uvicorn backend.auth.app:app --reload --host 0.0.0.0 --port 8000
```

4) Testar no browser ou curl: `http://localhost:8000/health`

---

## 6) Rodando testes localmente

### A) Usando o venv (recomendado para desenvolvimento)

1) Ative o `.venv` como acima e então:

```powershell
# Exemplo: rodar testes do auth
pytest backend/auth/tests/test_auth.py -q

# Rodar todos os testes do backend:
pytest backend -q
```

> Se o comando `pytest` não for encontrado, verifique se instalou `pytest` no venv: `pip install pytest`.

### B) Rodando testes via Docker Compose (sem instalar nada localmente)

```bash
# Executa pytest dentro do serviço auth
docker compose run --rm auth pytest backend/auth/tests/test_auth.py -q
```

---

## 7) Executando scripts úteis

- Iniciar servidor auth no Windows (script pronto):

```powershell
scripts\dev_run_auth.ps1
```

- Script para build + upload do artefato (requer AWS CLI configurado):

```bash
# Linux / Mac
./scripts/build_and_upload.sh auth <s3-bucket-name>

# Windows (Git Bash / WSL) similar
```

> Atenção: para scripts que chamam AWS CLI, certifique-se de ter `AWS_ACCESS_KEY_ID` e `AWS_SECRET_ACCESS_KEY` configurados no seu ambiente ou perfil.

---

## 8) Dicas de troubleshooting (comandos úteis)

- 'pytest' não encontrado: ative o venv e rode `pip install -r backend/auth/requirements.txt`.
- Porta em uso: verifique se outro processo usa a porta (Windows: `netstat -a -b -n`) e pare-o antes.
- Ver logs Docker: `docker compose logs -f auth` (ou troca `auth` por outro serviço).
- Resetar DB de testes (usuário JSON): apague `backend/auth/data/users.json` (ele será recriado vazio nos testes).

---

## 9) Próximos passos sugeridos

- Implementar e testar o adaptador Lambda (Mangum) para facilitar deploy sem mudar o código FastAPI.
- Integrar testes E2E que rodem contra a stack Docker levantada.
- Documentar como empacotar e subir artefatos para o bucket S3 (já existe script `build_and_upload.sh`).

---

Se quiser, eu posso agora:
- A) criar um script `make` ou `invoke` para automatizar os passos comuns (start, test, stop); ou
- B) adicionar instruções para macOS/Linux com exemplos idênticos.

Diga A ou B (ou ambos) e eu continuo. 
