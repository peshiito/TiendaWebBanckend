# Dependencias

## Base de datos

npm install mysql2
npm install -D @types/node

## Carpetas

backend/
├── src/
│ ├── database/
│ │ ├── connection.ts
│ │ └── schema.sql
│ ├── controllers/
│ │ ├── auth.controller.ts
│ │ ├── user.controller.ts
│ │ ├── branch.controller.ts
│ │ ├── product.controller.ts
│ │ ├── inventory.controller.ts
│ │ ├── order.controller.ts
│ │ ├── invoice.controller.ts
│ │ ├── finance.controller.ts
│ │ ├── cash.controller.ts
│ │ └── site.controller.ts
│ ├── models/
│ │ ├── user.model.ts
│ │ ├── branch.model.ts
│ │ ├── product.model.ts
│ │ ├── inventory.model.ts
│ │ ├── order.model.ts
│ │ ├── invoice.model.ts
│ │ ├── finance.model.ts
│ │ ├── cash.model.ts
│ │ └── site.model.ts
│ ├── routes/
│ │ ├── auth.routes.ts
│ │ ├── user.routes.ts
│ │ ├── branch.routes.ts
│ │ ├── product.routes.ts
│ │ ├── inventory.routes.ts
│ │ ├── order.routes.ts
│ │ ├── invoice.routes.ts
│ │ ├── finance.routes.ts
│ │ ├── cash.routes.ts
│ │ └── site.routes.ts
│ ├── services/
│ │ ├── auth.service.ts
│ │ ├── invoice.service.ts
│ │ └── cash.service.ts
│ ├── middlewares/
│ │ ├── auth.middleware.ts
│ │ ├── role.middleware.ts
│ │ ├── validate.middleware.ts
│ │ └── error.middleware.ts
│ ├── utils/
│ │ ├── response.ts
│ │ ├── logger.ts
│ │ └── activityLog.ts
│ ├── types/
│ │ └── index.ts
│ ├── routes.ts
│ └── index.ts
├── uploads/
│ └── invoices/
├── docker-compose.yml
├── .env
├── .env.example
├── .gitignore
└── tsconfig.json
