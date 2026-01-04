finance-mlp/
  README.md
  LICENSE
  .gitignore
  .editorconfig

  docs/
    architecture/
      overview.md
      decisions/
        adr-0001-tech-stack.md
        adr-0002-dynamodb-model.md
        adr-0003-auth-cognito.md
    api/
      openapi.yaml
      postman_collection.json
    data-model/
      dynamodb-items-examples.json
      category-rules.md
    ux/
      flows.md
      wireframes/

  apps/
    mobile-web/
      README.md
      ionic.config.json
      package.json
      angular.json
      capacitor.config.ts
      tsconfig.json
      src/
        app/
          core/
            auth/
              auth.service.ts
              auth.guard.ts
              token.interceptor.ts
            api/
              api-client.service.ts
              endpoints.ts
            state/
              app.store.ts
            utils/
              date.util.ts
              money.util.ts
              normalize-merchant.util.ts
          features/
            inbox/
              inbox.page.ts
              inbox.page.html
              inbox.page.scss
              inbox.routes.ts
              components/
              services/
            accounts/
            cards/
            bills/
            transactions/
            reports/
            settings/
          shared/
            components/
            pipes/
            directives/
            models/
              account.model.ts
              card.model.ts
              transaction.model.ts
              inbox-item.model.ts
          app.component.ts
          app.routes.ts
        assets/
        environments/
          environment.ts
          environment.prod.ts

      android/                 # gerado pelo Capacitor
      ios/                     # gerado pelo Capacitor

  services/
    api/
      README.md
      pyproject.toml
      poetry.lock              # ou requirements.txt, escolha um padrão
      src/
        app/
          __init__.py
          main.py              # handler principal / roteador (monolambda inicial)
          config.py
          logging.py
          errors.py
          auth/
            __init__.py
            jwt.py
            permissions.py
          domain/
            __init__.py
            accounts/
              models.py
              service.py
              repository.py
              routes.py
            cards/
              models.py
              service.py
              repository.py
              routes.py
            inbox/
              models.py
              service.py
              repository.py
              routes.py
            transactions/
              models.py
              service.py
              repository.py
              routes.py
            bills/
              models.py
              service.py
              repository.py
              routes.py
            reports/
              models.py
              service.py
              repository.py
              routes.py
            forecasting/
              models.py
              service.py
          adapters/
            __init__.py
            dynamodb/
              client.py
              tables.py
              key_builder.py
              queries.py
            s3/
              presign.py
            csv/
              parser.py
              mapping.py
              normalization.py
          shared/
            __init__.py
            dtos.py
            validators.py
            money.py
            dates.py
            merchant_normalizer.py
      tests/
        unit/
        integration/

    importer/
      README.md
      pyproject.toml
      src/
        app/
          handler.py            # lambda do S3 event -> cria itens de inbox
          config.py
          csv/
            parser.py
            normalization.py
          categorization/
            rules_engine.py
          dynamodb/
            repository.py
      tests/

  infra/
    README.md
    cdk/                        # se usar AWS CDK (recomendado)
      package.json              # se CDK em TS
      cdk.json
      bin/
        app.ts
      lib/
        stacks/
          backend-stack.ts      # API GW + Lambdas + DynamoDB + S3 + Cognito
          auth-stack.ts
        constructs/
          api-gateway.ts
          lambda.ts
          dynamodb.ts
          s3.ts
          cognito.ts
        config/
          dev.ts
          prod.ts
    # ou terraform/             # se preferir Terraform

  scripts/
    dev/
      run-local.sh              # rodar backend local (SAM/localstack opcional)
      seed-dynamodb.py          # popular dados iniciais
    ci/
      build.sh
      deploy.sh

  .github/
    workflows/
      ci.yml
      deploy-dev.yml
      deploy-prod.yml

  env/
    example.env                 # exemplo de variáveis (não commitar segredos)
