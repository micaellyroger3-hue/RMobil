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
- Cadastro de motorista/entregador com aprovação manual; o usuário não pode aprovar o próprio cadastro.
- Presença online e atualização da localização enquanto o app está aberto.
- Rastreamento do profissional no mapa do passageiro durante viagens/entregas aceitas, com atualização em tempo real via Supabase Realtime e rota estimada.
- Alertas em tempo real no app para novas ofertas e mudanças de estado, com vibração e notificações locais quando o usuário concede permissão.
- Painel administrativo restrito ao papel `admin`, com fila de aprovação/reprovação de motoristas, contagem de profissionais online e corridas ativas.
- RMobil Protege: ligação para 190, registro de ocorrência, contatos de confiança e captura voluntária local de áudio/vídeo.

## Limites importantes desta versão
- Mapa e rotas usam serviços públicos OpenStreetMap, Photon e OSRM. A rota não considera trânsito ao vivo e esses serviços públicos não oferecem SLA comercial.
- O rastreamento exige permissão de localização e o aplicativo do profissional aberto; o Android pode suspender atualizações em segundo plano. Os alertas funcionam enquanto o app está conectado; push real em segundo plano ainda não está configurado.
- O valor de entrega é uma estimativa de teste com divisão inicial 80/20; tarifas comerciais e repasses precisam ser homologados.
- Pagamentos dentro do app não estão conectados. Dinheiro, Pix e cartão na maquininha são acertos externos; não há cobrança ou confirmação automática.
- Áudio/vídeo permanece no aparelho/sessão; não há upload protegido nem painel de investigação.
- O botão 190 apenas abre a ligação telefônica. Não chama a polícia automaticamente nem compartilha localização com autoridades.
- O painel administrativo inicial de motoristas/corridas está implementado; gerenciamento de ocorrências, lojas, entregas, repasses e suporte ainda precisa ser ampliado.
- Nenhuma conta possui atualmente o papel `admin` no banco; é necessário atribuir esse papel à conta responsável por procedimento seguro antes de acessar a área administrativa.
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
