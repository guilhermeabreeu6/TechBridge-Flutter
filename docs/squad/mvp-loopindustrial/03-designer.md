# 03 · Designer — Tema e protótipo das telas

## Tema (do pitch)
| Token | Cor | Uso |
|---|---|---|
| `slate` | `#44546A` | AppBar, hero, botão primário (fundo dos slides) |
| `mist` | `#E1E1EB` | cards claros, indicador da navbar (cards dos slides) |
| `ink` | `#111116` | cards de destaque / feature tiles (slide 4) |
| `eco` | `#4F8A68` | métricas de CO₂ e ações sustentáveis |
| `background` | `#F4F4F8` | fundo das telas |

Tipografia: **Playfair Display** (títulos, serifada como no pitch) + **Open Sans** (texto).
Padrão de seção: overline em caixa alta ("A SOLUÇÃO") + título serifado.

## Navegação
`Splash → Login ⇄ Cadastro → Shell (NavigationBar)`
Abas: **Início** (dashboard) · **Marketplace** · **Meus resíduos** · **Negociações** · **Perfil**

## Protótipos (wireframes)
```
LOGIN                       INÍCIO (dashboard)          MARKETPLACE
┌──────────────────────┐    ┌──────────────────────┐    ┌──────────────────────┐
│▓▓ TECH BRIDGE ▓▓▓▓▓▓▓│    │▓ Olá, Metalúrgica ▓▓▓│    │▓ Marketplace ▓▓▓▓▓▓▓▓│
│▓ LoopIndustrial     ▓│    │▓ [CO₂ 2.780 kg  ]eco▓│    │ [🔍 buscar...      ] │
│▓ Conectando resíduos▓│    │┌────────┐┌────────┐  │    │ (Todos)(Metal)(Plást)│
│▓ a oportunidades.   ▓│    ││Resíduos││Interess│  │    │┌────────────────────┐│
│ E-mail [__________]  │    ││ ativos ││pendente│  │    ││Retalhos de aço  ●  ││
│ Senha  [__________]  │    │└────────┘└────────┘  │    ││1.200 kg · MG       ││
│ [      Entrar      ] │    │ DIFERENCIAL          │    ││Metalúrgica Alfa    ││
│ Criar conta          │    │ █ Relatório PNRS   > │    │└────────────────────┘│
│ (demo preenchida)    │    │ █ Transações       > │    │ ...                  │
└──────────────────────┘    └──────────────────────┘    └──────────────────────┘
DETALHE DO RESÍDUO          MEUS RESÍDUOS               NEGOCIAÇÕES
┌──────────────────────┐    ┌──────────────────────┐    ┌──────────────────────┐
│▓ Retalhos de aço ▓▓▓▓│    │▓ Meus resíduos ▓▓▓▓▓▓│    │ [Recebidos][Enviados]│
│ ● Disponível         │    │┌────────────────────┐│    │┌────────────────────┐│
│ Material  Aço        │    ││Pallets  ● Reservado││    ││Construtora Beta    ││
│ Qtd       1.200 kg   │    ││⋮ editar/inativar   ││    ││"Temos interesse"   ││
│ Local     Contagem/MG│    │└────────────────────┘│    ││[Recusar][Aceitar]  ││
│[eco] CO₂ evitável    │    │                      │    │└────────────────────┘│
│ █ Frete 18 km R$216  │    │                 (+)  │    │                      │
│ [  Tenho interesse  ]│    │                      │    │                      │
└──────────────────────┘    └──────────────────────┘    └──────────────────────┘
```
Componentes usados: `TBHeroHeader`, `TBCard`, `TBStatusChip`, `TBMetricCard`, `TBFeatureTile`,
`TBButton`, `TBTextField`, `TBEmptyState`, `TBErrorView`, `TBLoading`, `TBSectionHeader`.

Mapa de status → tom: available=success · reserved=warning · sold=info · inactive=neutral ·
pending=warning · accepted=success · rejected/cancelled=danger · completed=eco.
