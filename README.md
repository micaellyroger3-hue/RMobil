# RMobil

Aplicativo web/PWA de mobilidade, corridas e entregas em Juiz de Fora (MG).

## Recursos conectados
- Interface responsiva escura, preparada para celular e instalação PWA.
- Mapa real OpenStreetMap com Leaflet, centralizado em Juiz de Fora.
- Localização do aparelho sob permissão do usuário; botão para usar a posição atual como origem.
- Autocomplete de endereços via Photon/Komoot e rota estimada via OSRM.
- Atalho para abrir o destino no Waze.
- Autenticação Supabase e histórico compartilhado.
- Solicitação de corridas de carro e moto, ofertas para motoristas aprovados, aceite concorrente e estados da viagem.
- Solicitação de entrega avulsa com descrição do pacote, coleta/destino, orçamento e divisão inicial de 80% para o entregador / 20% plataforma; ofertas para entregadores aprovados.
- Cadastro separado por perfil: cliente, motorista/entregador e solicitação de acesso do proprietário.
- Criação automática do perfil básico e do papel inicial de cliente no Auth; conta de motorista recebe papel de parceiro ao enviar o cadastro profissional.
- Cadastro profissional com veículo, placa, marca, modelo, cor e envio de CNH/CRLV para bucket privado, com acesso restrito ao próprio profissional e à equipe administrativa.
- Aprovação separada dos documentos e do cadastro profissional; o parceiro só fica online após aprovação.
- Presença online e atualização da localização enquanto o app está aberto.
- Rastreamento do profissional no mapa do passageiro durante viagens/entregas aceitas, com atualização em tempo real via Supabase Realtime e rota estimada.
- Alertas em tempo real no app para novas ofertas e mudanças de estado, com vibração e notificações locais quando o usuário concede permissão.
- Painel administrativo restrito ao papel `admin`, com fila de aprovação/reprovação de motoristas, análise de CNH/CRLV, solicitações de acesso do proprietário, contagem de profissionais online, corridas ativas e totais gerenciais de corridas concluídas/comissão registrada.
- RMobil Protege: ligação para 190, registro de ocorrência, contatos de confiança e captura voluntária local de áudio/vídeo.

## Limites importantes desta versão
- Mapa e rotas usam serviços públicos OpenStreetMap, Photon e OSRM. A rota não considera trânsito ao vivo e esses serviços públicos não oferecem SLA comercial.
- O rastreamento exige permissão de localização e o aplicativo do profissional aberto; o Android pode suspender atualizações em segundo plano. Os alertas funcionam enquanto o app está conectado; push real em segundo plano ainda não está configurado.
- O valor de entrega é uma estimativa de teste com divisão inicial 80/20; tarifas comerciais e repasses precisam ser homologados.
- Pagamentos dentro do app não estão conectados. Dinheiro, Pix e cartão na maquininha são acertos externos; não há cobrança ou confirmação automática.
- Áudio/vídeo permanece no aparelho/sessão; não há upload protegido nem painel de investigação.
- O botão 190 apenas abre a ligação telefônica. Não chama a polícia automaticamente nem compartilha localização com autoridades.
- O painel administrativo inicial de motoristas, documentos e corridas está implementado; conciliação financeira de pagamentos, repasses automáticos, gerenciamento completo de ocorrências, lojas e suporte ainda precisa ser ampliado.
- O cadastro do proprietário gera uma solicitação pendente; o papel `admin` não pode ser escolhido pelo usuário nem concedido pelo próprio navegador. A primeira conta do proprietário precisa ser validada e promovida por procedimento administrativo seguro antes de abrir o painel.
- A área de loja/pedidos do comércio e integração com pedidos de lojas precisam de homologação específica.
- Cache offline cobre o shell básico; autenticação, mapas, geocodificação, rotas e despacho precisam de internet.

## Homologação
Testar com contas separadas de passageiro e profissional em aparelhos distintos: criar conta, cadastrar veículo, aprovar manualmente o perfil, ficar online, solicitar corrida/entrega, aceitar oferta, acompanhar localização, concluir/cancelar e validar isolamento RLS. Não operar comercialmente antes de validar suporte, termos, LGPD, seguro, pagamentos e procedimentos de segurança.

**Status:** mapa real e fluxos iniciais de corrida/entrega conectados; aguardando testes reais com dois aparelhos e homologação de operação.


## RMobil Shopping (nova área)
- Nova aba Shopping com tema grafite/laranja, responsiva para celular.
- Atalhos para TikTok Shop, Shopee e Mercado Livre e links oficiais de cadastro nos programas de afiliados.
- Permite salvar links próprios de afiliado neste aparelho; os links são validados por domínio HTTPS da plataforma.
- Categorias de busca e contador local de cliques. O contador não representa vendas ou comissões.
- **Importante:** para gerar comissão, é necessário ter conta aprovada e usar links de afiliado emitidos pela própria plataforma. Relatórios de venda/comissão permanecem nos painéis oficiais; ainda não existe API de conciliação de comissões integrada ao RMobil.

## Pagamentos Pix de corridas — preparação (31/12/2026)
- Foi adicionada a migration `20261231_000005_ride_pix_payment_intents.sql` com a tabela `ride_payment_intents`, relacionando uma cobrança Pix a uma corrida, ao passageiro e à referência externa do provedor.
- A tabela prevê QR Code/copia-e-cola, validade, estado do pagamento e identificador do pagamento no provedor.
- RLS permite leitura pelo passageiro dono da cobrança e por administradores; clientes não podem criar, alterar ou confirmar pagamentos diretamente no navegador.
- **Ainda não está ativo em produção:** a migration precisa ser aplicada após backup e revisão; a Edge Function de criação de cobrança e webhook ainda precisa ser implementada/configurada; credenciais oficiais do Mercado Pago e URL de webhook ainda não foram fornecidas; não há cobrança real nem confirmação automática nesta etapa.
- Não armazenar Access Token, Client Secret ou credenciais do Mercado Pago no frontend, GitHub ou tabelas acessíveis ao cliente. Usar Supabase Edge Function e secrets.
- Antes de ativar cobrança real, homologar conta/atividade comercial da RMobil com o Mercado Pago e validar o modelo de recebimento e repasse dos motoristas. Até lá, manter pagamentos reais desativados.
