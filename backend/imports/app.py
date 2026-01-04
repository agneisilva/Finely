from fastapi import FastAPI

app = FastAPI(title='Finely - Imports')

@app.get('/health')
def health():
    return {'status': 'ok', 'service': 'imports'}

@app.post('/imports/presign')
def presign():
    return {'url': 'http://example.local/upload'}
