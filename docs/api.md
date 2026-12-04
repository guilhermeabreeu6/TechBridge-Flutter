# API LoopIndustrial — Contrato (requests e responses)

> Contrato herdado do backend de referência [LoopIndustrial](https://github.com/guilhermeabreeu6/LoopIndustrial)
> (FastAPI), ampliado com os diferenciais do pitch (CO₂, PNRS, logística).
> O app Flutter consome este contrato pela interface `ApiClient`; hoje a implementação ativa é o
> **mock** (`lib/data/services/mock/mock_api_client.dart`), que segue exatamente estes formatos.

- Base URL (real): `http://localhost:8000`
- Formato: JSON, UTF-8, datas em ISO-8601
- Autenticação: `Authorization: Bearer <access_token>` em todas as rotas marcadas com 🔒
- Erros: `{"detail": "mensagem"}` com o status HTTP correspondente

## Enums

| Campo | Valores |
|---|---|
| `Residue.status` | `available`, `reserved`, `sold`, `inactive` |
| `Interest.status` | `pending`, `accepted`, `rejected`, `cancelled`, `completed` |
| `Transaction.status` | `completed` |
| `unit` | `kg`, `t`, `m3`, `un`, `L` |
| `material_type` | `metal`, `steel`, `aluminum`, `copper`, `plastic`, `paper`, `cardboard`, `glass`, `wood`, `textile`, `rubber`, `other` |

---

## 1. Empresas

### POST /companies/register
Request
```json
{
  "company_name": "Metalúrgica Alfa",
  "email": "contato@alfa.com",
  "password": "123456",
  "city": "Belo Horizonte",
  "state": "MG",
  "industry": "Metalurgia"
}
```
Response `201`
```json
{
  "id": 1,
  "company_name": "Metalúrgica Alfa",
  "email": "contato@alfa.com",
  "city": "Belo Horizonte",
  "state": "MG",
  "industry": "Metalurgia",
  "created_at": "2026-12-04T10:00:00Z"
}
```
Erros: `400` `{"detail": "Email already registered."}`, `422` validação.

### POST /companies/login
Request
```json
{ "email": "contato@alfa.com", "password": "123456" }
```
Response `200`
```json
{ "access_token": "eyJhbGciOi...", "token_type": "bearer" }
```
Erros: `401` `{"detail": "Invalid email or password."}`

### GET /companies/me 🔒
Response `200`: mesmo objeto de `register`.

---

## 2. Resíduos

Objeto `Residue`
```json
{
  "id": 10,
  "title": "Retalhos de aço carbono",
  "description": "Sobras de corte a laser, chapas de 2 a 6 mm.",
  "material_type": "steel",
  "quantity": 1200.0,
  "unit": "kg",
  "city": "Contagem",
  "state": "MG",
  "status": "available",
  "company_id": 1,
  "created_at": "2026-12-01T09:30:00Z",
  "company": {
    "id": 1, "company_name": "Metalúrgica Alfa",
    "city": "Belo Horizonte", "state": "MG", "industry": "Metalurgia"
  }
}
```

### GET /residues 🔒 — marketplace
Query (todos opcionais): `search`, `material_type`, `city`, `state`, `min_quantity`, `status_value` (padrão `available`).
Response `200`: `Residue[]` de **outras** empresas.

### GET /residues/my-residues 🔒
Response `200`: `Residue[]` da empresa logada (todos os status).

### GET /residues/{id} 🔒
Response `200`: `Residue`. Erro `404` `{"detail": "Residue not found."}`

### POST /residues 🔒
Request
```json
{
  "title": "Retalhos de aço carbono",
  "description": "Sobras de corte a laser.",
  "material_type": "steel",
  "quantity": 1200,
  "unit": "kg",
  "city": "Contagem",
  "state": "MG"
}
```
Response `201`: `Residue` com `status: "available"`.

### PUT /residues/{id} 🔒
Request: qualquer subconjunto dos campos de criação. Response `200`: `Residue`.
Erros: `403` se não for o dono, `404`, `400` se o resíduo estiver `reserved`/`sold`
(`"Reserved or sold residues cannot be edited."`).

### PATCH /residues/{id}/status 🔒
Request `{ "status": "inactive" }` → Response `200`: `Residue`.
O dono só alterna `available` ⇄ `inactive`; `reserved`/`sold` são definidos pela negociação (`400` caso contrário).

### DELETE /residues/{id} 🔒
Response `204` (sem corpo).

---

## 3. Interesses (negociação)

Objeto `Interest`
```json
{
  "id": 5,
  "message": "Temos interesse em retirar semanalmente.",
  "status": "pending",
  "residue_id": 10,
  "interested_company_id": 2,
  "owner_company_id": 1,
  "created_at": "2026-12-03T14:00:00Z",
  "residue": { "id": 10, "title": "Retalhos de aço carbono", "material_type": "steel",
               "quantity": 1200.0, "unit": "kg", "city": "Contagem", "state": "MG", "status": "available" },
  "interested_company": { "id": 2, "company_name": "Construtora Beta", "email": "compras@beta.com",
                          "city": "Betim", "state": "MG", "industry": "Construção civil" },
  "owner_company": { "id": 1, "company_name": "Metalúrgica Alfa", "email": "contato@alfa.com",
                     "city": "Belo Horizonte", "state": "MG", "industry": "Metalurgia" }
}
```

### POST /interests/residues/{residue_id} 🔒
Request `{ "message": "Temos interesse..." }` → Response `201`: `Interest` (`pending`).
Erros `400`: resíduo indisponível, resíduo próprio, interesse pendente duplicado. `404`: resíduo inexistente.

### GET /interests/sent 🔒 · GET /interests/received 🔒
Response `200`: `Interest[]`.

### PATCH /interests/{id}/status 🔒
Request `{ "status": "accepted" | "rejected" | "cancelled" }`
- `accepted`/`rejected`: só o dono do resíduo. Aceitar muda o resíduo para `reserved`.
- `cancelled`: só quem enviou, e apenas se ainda não aceito.
- Todas as transições partem de `pending`; caso contrário `400` `{"detail": "Only pending interests can be updated."}`.

Response `200`: `Interest`. Erros `400`/`403`/`404`.

### PATCH /interests/{id}/complete 🔒
Request `{ "final_notes": "Retirada em 05/12." }`
Regras: só o dono; interesse `accepted` e resíduo `reserved`. Resultado: interesse `completed`,
resíduo `sold` e uma `Transaction` criada.
Response `200`: `Interest`.

---

## 4. Transações

Objeto `Transaction`
```json
{
  "id": 3,
  "residue_id": 10, "interest_id": 5,
  "seller_company_id": 1, "buyer_company_id": 2,
  "material_type": "steel", "quantity": 1200.0, "unit": "kg",
  "status": "completed",
  "final_notes": "Retirada em 05/12.",
  "completed_at": "2026-12-04T16:00:00Z",
  "residue": { "...": "igual a Interest.residue" },
  "seller_company": { "...": "empresa" },
  "buyer_company": { "...": "empresa" }
}
```

### GET /transactions 🔒 · GET /transactions/sales 🔒 · GET /transactions/purchases 🔒
Response `200`: `Transaction[]` (todas, vendas ou compras da empresa logada).

---

## 5. Dashboard e impacto

### GET /dashboard/summary 🔒
```json
{
  "total_residues": 6, "available_residues": 3, "reserved_residues": 1,
  "sold_residues": 1, "inactive_residues": 1,
  "sent_interests": 2, "received_interests": 4,
  "pending_received_interests": 2, "accepted_received_interests": 1,
  "completed_sales": 1, "completed_purchases": 1
}
```

### GET /impact/summary 🔒
```json
{ "completed_transactions": 2, "total_sold_quantity": 1700.0, "estimated_co2_saved_kg": 2780.0 }
```
Cálculo: `quantidade × fator(material)` (kg CO₂ por kg). Fatores: metal 1.8, steel 1.9,
aluminum 9.0, copper 3.5, plastic 2.5, paper 1.1, cardboard 1.0, glass 0.6, wood 0.9,
textile 2.0, rubber 2.8, outros 1.0. Conversão para kg: `t` e `m3` ×1000; `kg`, `L` e `un` ×1
(densidade 1 assumida — simplificação do MVP). O impacto da empresa soma vendas **e** compras concluídas.

### GET /impact/estimate?material_type=steel&quantity=1200&unit=kg 🔒 *(novo)*
```json
{ "material_type": "steel", "quantity_kg": 1200.0, "factor": 1.9, "estimated_co2_saved_kg": 2280.0 }
```

### GET /logistics/estimate/{residue_id} 🔒 *(novo, diferencial "Logística Otimizada")*
```json
{
  "residue_id": 10,
  "distance_km": 18.0,
  "recommended_vehicle": "Caminhão toco",
  "estimated_cost_brl": 216.0,
  "transport_co2_kg": 15.1
}
```

### GET /reports/pnrs 🔒 *(novo, diferencial "Conformidade Legal")*
Relatório de logística reversa (Lei 12.305/2010) da empresa logada.
```json
{
  "company_name": "Metalúrgica Alfa",
  "generated_at": "2026-12-04T18:00:00Z",
  "period": "2026",
  "total_diverted_kg": 1700.0,
  "estimated_co2_saved_kg": 2780.0,
  "items": [
    { "transaction_id": 3, "material_type": "steel", "quantity_kg": 1200.0,
      "destination_company": "Construtora Beta", "completed_at": "2026-12-04T16:00:00Z" }
  ]
}
```
