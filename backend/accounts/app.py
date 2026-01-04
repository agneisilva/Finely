from fastapi import FastAPI

app = FastAPI(title='Finely - Accounts')

@app.get('/health')
def health():
    return {'status': 'ok', 'service': 'accounts'}

@app.get('/accounts')
def list_accounts():
    # placeholder: return empty list
    return []
