from fastapi import FastAPI

app = FastAPI(title='Finely - Reports')

@app.get('/health')
def health():
    return {'status': 'ok', 'service': 'reports'}

@app.get('/reports/month-summary')
def month_summary():
    return {'month': 'YYYY-MM', 'income': 0, 'expenses': 0}
