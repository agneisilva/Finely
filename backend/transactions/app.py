from fastapi import FastAPI

app = FastAPI(title='Finely - Transactions')

@app.get('/health')
def health():
    return {'status': 'ok', 'service': 'transactions'}

@app.get('/transactions')
def list_transactions():
    return []
