# RMobil

Aplicativo web/PWA para mobilidade urbana, corridas e entregas em Juiz de Fora (MG).

## Recursos implementados na interface
- Tema escuro grafite e âmbar, responsivo para celular.
- Mapa Leaflet com base OpenStreetMap.
- Busca de endereços com sugestões (Photon/Komoot).
- Cálculo de rota e distância/tempo estimados via OSRM.
- Atalho de navegação para Waze.
- Autenticação Supabase (criar conta, entrar e sair).
- Solicitação autenticada de corridas de carro e moto na tabela `ride_trips`.
- Cadastro inicial de veículo vinculado à conta.
- Localização do motorista gravada em `driver_live_locations` quando autorizado.
- PWA e cache do shell do aplicativo.

## Limitações importantes antes de operação comercial
- O serviço de despacho/seleção de motoristas, aceite concorrente, notificações e rastreamento ao vivo completo ainda precisa ser implantado e testado.
- Entrega avulsa ainda não está conectada ao fluxo seguro de despacho.
- A rota OSRM pública é estimativa e não fornece trânsito ao vivo nem SLA de produção. Waze abre a navegação externa.
- Cartão nesta etapa significa pagamento presencial na maquininha do motorista. Cobrança online exige contrato/conta e credenciais de um provedor de pagamentos; não armazenar dados de cartão no RMobil.
- Tarifas e percentuais de motorista/plataforma precisam ser definidos e aprovados antes de ativar cotações e repasses.
- A aprovação de documentos e cadastro do motorista é necessária antes de aceitar corridas.
- Endereçamento gratuito usa serviços públicos de terceiros, sujeitos a limites e disponibilidade.

Não utilizar para operação comercial até concluir os itens acima, testes de segurança/RLS, testes em aparelhos diferentes e homologação de pagamentos.
