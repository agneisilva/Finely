A seguir vai uma arquitetura “inteira” pensando exatamente no que você pediu: **poucas consultas por dia**, **zero servidor rodando 24/7**, **pagar só quando usar**, **REST API**, **AWS**, **maximizar free tier**, com **Angular + Ionic (web + app)** e **backend Python**.

Vou desenhar como se fosse um PRD técnico + arquitetura de referência (MLP agora e extensões futuras).

---

## 1) Objetivos de Arquitetura

1. Custo mínimo: pagar por uso, aproveitar free tier.
2. Zero infra “always on”: nada de EC2/ECS rodando.
3. API REST clara e estável.
4. Segurança desde o começo (auth, isolamento do casal/família).
5. Evolução fácil: adicionar IA, notificações, Open Finance, relatórios avançados sem reescrever tudo.

---

## 2) Visão Geral (Componentes)

### Frontend

* **Ionic + Angular**: um único código para:

  * **PWA (web)** e
  * **apps mobile** via **Capacitor** (Android/iOS)

### Backend (Serverless)

* **Amazon API Gateway (REST API)** → recebe requisições do app
* **AWS Lambda (Python)** → executa regras de negócio sob demanda
* **Amazon DynamoDB** → banco NoSQL serverless (paga por request e armazenamento)
* **Amazon Cognito (User Pool)** → autenticação (login do casal) e emissão de JWT
* **Amazon S3** → upload de arquivos (CSV de extrato) e armazenamento barato
* **EventBridge Scheduler** (futuro/MLP+): agendamentos para avisos/rotinas
* **SNS / Pinpoint** (futuro): push notifications (Android/iOS)
* **CloudWatch Logs + Metrics**: observabilidade e troubleshooting

**Por que esse combo?**
Porque **não tem servidor ligado**, você paga essencialmente por chamadas e armazenamento, e ainda tem free tier relevante.

---

## 3) Autenticação e Segurança (Cognito + JWT)

### Fluxo

1. Usuário faz login (email/senha) no app.
2. Cognito retorna **JWT** (id/access token).
3. App chama a REST API com `Authorization: Bearer <token>`.
4. API Gateway valida o JWT (Authorizer Cognito).
5. Lambda recebe `userId` (sub do Cognito) e aplica regras de isolamento.

### Requisito de isolamento “casal/família”

* Você terá um conceito de **Family/Household** (ex.: `householdId`)
* Cada usuário (Cognito `sub`) pertence a um `householdId`
* Toda leitura/gravação carrega `householdId` como partição/escopo
* Resultado: ninguém enxerga dados de outro household

---

## 4) Banco de Dados (DynamoDB) — desenhado para MLP e baixo custo

Como o uso é baixo, o DynamoDB é ótimo. Você pode começar com **On-Demand** (paga por request; sem provisionamento). Quando crescer, muda para provisionado com autoscaling.

### Modelo recomendado (simples e eficiente)

Use poucas tabelas (2 ou 3), evitando complexidade excessiva no MLP.

#### Tabela 1: `FinanceMain`

Guarda quase tudo (multi-entity) com padrões bem definidos.

* **PK**: `HOUSE#<householdId>`
* **SK**: `...` (varia por tipo)

Exemplos de SK:

* `USER#<userId>` (perfil/roles)
* `ACCOUNT#<accountId>`
* `CARD#<cardId>`
* `CATEGORY#<categoryId>`
* `TX#<yyyy-mm-dd>#<txId>` (transações “confirmadas”)
* `INBOX#<yyyy-mm-dd>#<itemId>` (itens importados pendentes)
* `BILL#<yyyy-mm-dd>#<billId>` (contas a pagar/receber)
* `RULE#<normalizedMerchant>` (memória de categorização)

#### Índices (GSIs) mínimos

* **GSI1 (por data)**: para listar transações por período rapidamente

  * GSI1PK: `HOUSE#<householdId>#TX`
  * GSI1SK: `<yyyy-mm-dd>#<txId>`

* **GSI2 (inbox)**: para revisar pendências

  * GSI2PK: `HOUSE#<householdId>#INBOX`
  * GSI2SK: `<status>#<yyyy-mm-dd>#<itemId>`

Isso te dá “extrato”, “inbox” e relatórios básicos sem complicar.

---

## 5) Upload e Importação Automática (S3 + Lambda)

### Objetivo do MLP

O usuário não lança transação por transação. Ele importa extrato e revisa.

### Fluxo de importação (barato e escalável)

1. App pede um **URL pré-assinado** para upload (endpoint REST)
2. Backend gera **Presigned URL** e devolve
3. App sobe o arquivo CSV direto para **S3** (sem passar pelo backend)
4. S3 dispara evento → **Lambda Importer**
5. Lambda lê o CSV, normaliza descrições, gera itens no `INBOX`
6. Usuário entra na tela “Inbox Financeiro” e confirma/corrige

### Vantagens

* upload não custa quase nada
* processamento sob demanda
* você mantém um histórico do arquivo (se quiser) barato no S3

---

## 6) Categorização Automática (Regra + Aprendizado) — sem “IA cara” no começo

### Camada 1 (MLP): Memória determinística

* Você cria um registro de regra:

  * chave: merchant normalizado (ex.: “IFOOD”, “UBER”, “NETFLIX”)
  * valor: categoriaId e confiança
* Ao importar um lançamento:

  * normaliza descrição
  * procura regra
  * aplica categoria automaticamente

### Camada 2 (MLP+ / Futuro próximo): Similaridade simples

* Heurísticas de normalização:

  * uppercase
  * remover números
  * remover sufixos “*BR”, “LTDA”
  * mapping de padrões

### Camada 3 (Futuro): LLM (quando realmente precisar)

* Somente quando:

  * não existe regra
  * similaridade falha
* Backend chama um provedor (OpenAI/Bedrock) e grava a sugestão + feedback do usuário
* Você controla custo chamando LLM apenas para “novos merchants”

**Importante**: no MLP você já entrega sensação de inteligência só com memória + normalização.

---

## 7) Cartões e Parcelamento

### Regras no backend

Quando o usuário confirma uma compra no cartão:

* Se for parcelado: gera N “sub-lançamentos futuros” ou um “plano de parcelas” + materialização por mês
* Fatura é calculada por:

  * janela entre fechamento e fechamento
* “Impacto na conta corrente”:

  * no **vencimento**, debita da conta vinculada ao cartão

### Estratégia de dados (MLP)

* Guardar a compra principal (metadata)
* Guardar parcelas como itens futuros (para forecasting e fatura)
* Ao pagar fatura, marcar status das parcelas como pagas (ou associar a um pagamento)

---

## 8) Forecasting (projeção de saldo) com baixo custo

Como uso é baixo, você não precisa pré-calcular tudo. Faça “on-demand”:

### Endpoint `/forecast?from=...&to=...`

A Lambda:

1. Busca saldo atual da conta
2. Carrega:

   * bills a vencer
   * parcelas futuras
   * receitas previstas
3. Simula dia a dia (ou por semana) e devolve curva de saldo projetado

Isso roda em milissegundos para um household pequeno e custa quase nada.

---

## 9) API REST (contratos principais)

### Autenticação

* `POST /auth/signup` (opcional se usar Cognito direto pelo app)
* `POST /auth/login` (geralmente via SDK Cognito no app)

### Household / Usuários

* `GET /me`
* `POST /household/invite` (futuro)
* `POST /household/join` (futuro)

### Contas

* `GET /accounts`
* `POST /accounts`
* `PATCH /accounts/{id}`
* `GET /accounts/{id}/balance`
* `GET /accounts/{id}/forecast?from&to`

### Cartões

* `GET /cards`
* `POST /cards`
* `GET /cards/{id}/statement?month=YYYY-MM`

### Inbox (revisão rápida)

* `GET /inbox?status=pending`
* `POST /inbox/{id}/confirm`
* `POST /inbox/batch-confirm`
* `PATCH /inbox/{id}` (corrigir categoria/valor/data)

### Transações

* `GET /transactions?from&to`
* `POST /transactions` (manual, quando necessário)
* `PATCH /transactions/{id}`

### Contas a pagar/receber

* `GET /bills?from&to&status`
* `POST /bills`
* `PATCH /bills/{id}`

### Importação

* `POST /imports/presign` (gera URL S3)
* `GET /imports` (histórico)
* `GET /imports/{id}` (status)

### Relatórios (MLP básico)

* `GET /reports/spend-by-category?month=YYYY-MM`
* `GET /reports/month-summary?month=YYYY-MM`

---

## 10) Deploy e Infra como Código (para reuso)

Para ser rápido e reaproveitável, recomendo fortemente usar **AWS CDK** (em Python ou TypeScript) ou **Terraform**.

Você terá:

* API Gateway + Rotas
* Lambdas (zip ou container)
* DynamoDB tables + GSIs
* S3 bucket + triggers
* Cognito User Pool
* IAM Roles com mínimo privilégio

**Padrão reusável**: “serverless monorepo”

* `/app` (Ionic Angular)
* `/infra` (CDK/Terraform)
* `/backend` (Lambdas Python)

---

## 11) Observabilidade e Qualidade

* CloudWatch Logs por Lambda
* CorrelationId por request (API Gateway → Lambda)
* Alarmes básicos (erros 5xx, throttling)
* DLQ (SQS) para importações que falharem (futuro/MLP+)

---

## 12) Custos (mentalidade “o mínimo possível”)

Com baixo uso, esse desenho tende a ficar perto de “quase zero”, especialmente em free tier:

* Lambda: free tier alto + custo por execução
* DynamoDB: custo por request; com pouco uso, centavos
* S3: barato; upload CSV é irrelevante
* Cognito: depende do volume de usuários (para você e esposa, ok)
* API Gateway: custo por chamada; com poucas chamadas/dia, muito baixo

Pontos que podem encarecer no futuro:

* LLM chamando muito (mitigar com regras e cache)
* Push notifications em massa
* Relatórios pesados (resolver com Athena/Glue mais tarde)

---

## 13) Mobile (Android/iOS) com Ionic + Capacitor

* O app será basicamente um “shell nativo” com sua aplicação Ionic dentro.
* Para iOS, para gerar o build final você normalmente precisa de **Mac/Xcode** (local) ou CI em macOS.

Arquiteturalmente, isso não muda nada na AWS: o app consome a mesma REST API.

---

## 14) Decisões recomendadas para o MLP (2 dias)

Para conseguir entregar rápido sem perder o norte:

1. DynamoDB (On-demand)
2. Cognito (auth pronto)
3. API Gateway REST + Lambdas Python (monolambda no começo)
4. S3 presigned upload + lambda importer
5. Inbox + regra de categorização (memória)
6. Forecast on-demand
7. Relatórios simples por agregação em runtime (por mês)

**Importante**: no começo você pode usar 1 Lambda “monolítica” com roteamento interno para acelerar. Depois você quebra em várias.

---

## Próximo passo prático (pra você codar já)

Se você quiser, eu posso te entregar na próxima resposta, já “pronto para implementação”:

1. Um diagrama textual “fluxo por fluxo” (login/import/inbox/forecast)
2. Um modelo DynamoDB detalhado (PK/SK/GSIs) com exemplos de itens JSON
3. Um esqueleto de API (OpenAPI/Swagger)
4. Estrutura de repositório + comandos iniciais (Ionic + CDK + Lambdas)
5. Checklist de segurança IAM (mínimo privilégio)

Me diga só uma coisa: você quer **DynamoDB** mesmo (mais barato e serverless), ou prefere **Postgres** (mais familiar para relatórios) aceitando um pouco mais de custo/complexidade? Eu recomendo DynamoDB pro seu cenário de “poucas consultas por dia e custo mínimo”.



Abaixo vai uma proposta de **domínios (DDD / Bounded Contexts)** para o seu app, e **uma Lambda por domínio** (separação por contexto). Ela é baseada nos módulos e endpoints que já levantamos (contas, cartões, inbox, importação, bills, relatórios e forecast).  

> Observação prática: para não virar “desespero”, a regra é **1 API Gateway** + **rotas por prefixo** apontando para cada Lambda. Você cria a infra **uma vez** por domínio e depois só adiciona endpoints dentro daquele domínio.

---

## 1) Identity & Access (IAM)

**Responsabilidade:** autenticação/autorização, identidade do usuário, tokens, permissões.
**Sugestão:** deixe **Cognito** como “dono” do contexto e minimize código aqui.
**Lambda:** `iam-api` (opcional; só se você precisar de endpoints auxiliares como “me”, onboarding, claims custom).
**Endereços típicos:**

* `GET /me` (retorna perfil + householdId + permissões) 

**Entidades principais:** UserProfile (espelho do Cognito), Role/Permission (futuro).

---

## 2) Household / Sharing (Família/Casal)

**Responsabilidade:** tudo que é “espaço compartilhado” (household), vínculo entre usuários e household, convites, papéis.
**Lambda:** `household-api`
**Endpoints:**

* `POST /household/invite` (futuro)
* `POST /household/join` (futuro) 

**Entidades:** Household, Membership, Invite.
**Regras:** isolamento de dados por `householdId` (chave de partição lógica).

---

## 3) Accounts (Contas financeiras)

**Responsabilidade:** contas (conta corrente, dinheiro, vale), saldos, vinculações (ex. conta do pagamento do cartão).
**Lambda:** `accounts-api`
**Endpoints:**

* `GET /accounts`
* `POST /accounts`
* `PATCH /accounts/{id}`
* `GET /accounts/{id}/balance` 

**Entidades:** Account, BalanceSnapshot (se você materializar), Transfer (se preferir separar de Transactions).
**Regras:** consistência de saldo (atual x projetado), validações de tipo de conta.

---

## 4) Cards & Statements (Cartões, faturas e parcelamento)

**Responsabilidade:** cartão, ciclo de fechamento/vencimento, cálculo de fatura, parcelas e impacto na conta corrente.
**Lambda:** `cards-api`
**Endpoints:**

* `GET /cards`
* `POST /cards`
* `GET /cards/{id}/statement?month=YYYY-MM` 

**Entidades:** Card, CardPurchase, InstallmentPlan, Statement.
**Regras chave:** “compra no cartão impacta conta corrente no vencimento”; parcelado gera N impactos futuros. 

---

## 5) Ledger / Transactions (Lançamentos confirmados)

**Responsabilidade:** registro oficial (ledger) de receitas, despesas, transferências, ajustes; edição e consulta por período.
**Lambda:** `transactions-api`
**Endpoints:**

* `GET /transactions?from&to`
* `POST /transactions` (lançamento manual quando necessário)
* `PATCH /transactions/{id}` 

**Entidades:** Transaction, MoneyMovement, Transfer.
**Regras:** imutabilidade parcial (opcional), trilha mínima de alterações (futuro: Audit).

---

## 6) Bills (Contas a pagar e a receber)

**Responsabilidade:** compromissos com vencimento e status (pendente/pago/atrasado), recorrência (futuro).
**Lambda:** `bills-api`
**Endpoints:**

* `GET /bills?from&to&status`
* `POST /bills`
* `PATCH /bills/{id}` 

**Entidades:** Bill, BillPayment, RecurrenceRule (futuro).
**Regras:** vencimento, atrasos, impacto no forecast.

---

## 7) Inbox (Revisão de importações e “semi-automação”)

**Responsabilidade:** caixa de entrada com itens importados pendentes; confirmação em lote; ajustes rápidos; conversão Inbox → Transaction/Bill/CardPurchase.
**Lambda:** `inbox-api`
**Endpoints:**

* `GET /inbox?status=pending`
* `POST /inbox/{id}/confirm`
* `POST /inbox/batch-confirm`
* `PATCH /inbox/{id}` 

**Entidades:** InboxItem, ReviewDecision.
**Regras:** fluxo de revisão “rápido e fluido”; confirmação cria lançamentos oficiais. (Esse domínio é um pilar do MLP.)

---

## 8) Import / Ingestion (Upload + parsing de extratos)

**Responsabilidade:** presign de S3, registro de importação, tracking de status; parsing/normalização (parte pode ficar no worker).
**Lambdas (2 peças):**

1. `imports-api` (REST “controle”)

   * `POST /imports/presign`
   * `GET /imports`
   * `GET /imports/{id}` 
2. `imports-worker` (assíncrona, acionada por evento do S3)

   * lê CSV, normaliza, cria InboxItems 

**Entidades:** ImportJob, ImportFile, ParseResult.

---

## 9) Categorization & Rules (Memória de categoria + aprendizagem)

**Responsabilidade:** regras de categorização (merchant/descrição → categoria), “aprende” com correções, aplica automaticamente em novos itens.
**Lambda:** `categorization-api` (ou embutir em `inbox-api` no começo)
**Endpoints (opcionais, mas úteis):**

* `GET /rules`
* `POST /rules`
* `DELETE /rules/{id}`
* `POST /categorize/preview` (testar classificação)

**Entidades:** Category, CategorizationRule, MerchantSignature.
**Regra chave:** “se já categorizou antes, não pede de novo”.

---

## 10) Forecasting (Projeção de saldo / impacto futuro)

**Responsabilidade:** simular saldo futuro por período, considerando bills, parcelas, receitas previstas e ciclos de fatura.
**Lambda:** `forecast-api`
**Endpoints:**

* `GET /forecast?from&to`
* ou `GET /accounts/{id}/forecast?from&to`  

**Entidades:** ForecastRequest, CashflowPoint, ProjectionAssumption.

---

## 11) Reporting / Analytics (Relatórios)

**Responsabilidade:** agregações por categoria/mês, comparativos receita x despesa, visão de eficiência (futuro).
**Lambda:** `reports-api`
**Endpoints:**

* `GET /reports/spend-by-category?month=YYYY-MM`
* `GET /reports/month-summary?month=YYYY-MM` 

**Entidades:** ReportQuery, ReportResult (DTOs).
**Nota:** esse domínio tende a crescer, então separar cedo ajuda.

---

## 12) Notifications (Alertas e lembretes)

**Responsabilidade:** avisos de contas a vencer, risco de saldo negativo, “fatura vence em X dias”, etc.
**Lambda:** `notifications-worker` (agendada via EventBridge) + `notifications-api` (preferências)
**Endpoints (futuro):**

* `GET/PUT /settings/notifications`

Esse domínio está alinhado com o “não deixar de pagar nada” e com alertas proativos.

---

# Sugestão de “mapa” rápido: prefixo → Lambda

* `/me`, `/auth/*` → `iam-api` (ou direto Cognito + `/me` no `household-api`)
* `/household/*` → `household-api`
* `/accounts/*` → `accounts-api`
* `/cards/*` → `cards-api`
* `/transactions/*` → `transactions-api`
* `/bills/*` → `bills-api`
* `/inbox/*` → `inbox-api`
* `/imports/*` → `imports-api`
* (evento S3) → `imports-worker`
* `/rules/*`, `/categorize/*` → `categorization-api`
* `/forecast*` → `forecast-api`
* `/reports/*` → `reports-api`

---

# Dica final para não explodir complexidade

Mesmo com “uma Lambda por domínio”, você mantém a sanidade se:

1. **1 stack** (CDK/Terraform) para tudo
2. **1 API Gateway** com roteamento por prefixo
3. Dentro de cada domínio, você pode continuar com um mini-monólito (FastAPI com routers) — só que isolado por contexto.

Se quiser, eu monto o **template CDK/SAM** com:

* API Gateway roteando por prefixo para essas Lambdas
* permissões IAM mínimas por domínio
* estrutura de pastas no backend compatível com esses bounded contexts (e já alinhada ao que você tem em `services/api/domain/*`). 
