# RMobil

Aplicativo web/PWA para mobilidade urbana, corridas e entregas em Juiz de Fora (MG).

## O que está conectado nesta etapa
- Interface responsiva para celular, tema escuro grafite e âmbar.
- Mapa Leaflet/OpenStreetMap, busca Photon/Komoot, rota estimada OSRM e atalho externo para Waze.
- Autenticação Supabase.
- Solicitação de corrida de carro e moto salva em `ride_trips`.
- Distribuição inicial para até cinco motoristas aprovados, com localização recente, por meio de `dispatch_ride`.
- Aceitação concorrente e protegida por `accept_ride_offer`: somente um motorista pode assumir cada corrida.
- Disponibilidade do motorista e atualização periódica de localização enquanto o app está aberto.
- Consulta de ofertas e viagens pela conta; ações de a caminho, iniciar, finalizar e cancelar.
- Área RMobil Protege: ligação para 190, registro de ocorrência, contatos de confiança e captura voluntária local de áudio/vídeo.
- PWA com cache básico do shell estático.

## O que ainda NÃO está pronto para operação comercial
- O cadastro de motorista exige aprovação manual. A aprovação deve ser feita por operador autorizado; o próprio motorista não pode se aprovar.
- O despacho é uma primeira versão por proximidade aproximada e não tem push notification. O motorista precisa manter o app aberto; o PWA pode ser suspenso em segundo plano.
- O passageiro ainda não vê a posição do motorista movendo-se no mapa em tempo real. O histórico atualiza o estado periodicamente.
- Entrega avulsa não está conectada ao fluxo de despacho de corridas.
- Não há provedor de pagamento conectado. Dinheiro, Pix e cartão na maquininha são formas de acerto externo; cartão não é cobrado dentro do app e Pix não é confirmado automaticamente.
- Tarifas, percentuais, repasses e liquidação financeira precisam de definição e integração com um provedor contratado.
- Áudio/vídeo é uma captura voluntária no navegador e fica somente na sessão do aparelho; não há upload, armazenamento seguro em nuvem nem fluxo de acesso para equipe de segurança.
- O botão 190 abre a ligação do telefone. O RMobil não aciona a polícia nem envia localização automaticamente.
- O cache offline mantém apenas a estrutura básica do PWA; autenticação, mapas, busca de endereço, despacho e sincronização exigem internet.
- OSRM/Photon/OpenStreetMap são serviços externos públicos, sem garantia de trânsito ao vivo ou disponibilidade comercial.

## Homologação obrigatória
Antes de divulgar ou operar com passageiros, testar com contas separadas de passageiro e motorista em aparelhos diferentes, aprovar cadastro de teste, solicitar e aceitar uma corrida, validar estados, localização, cancelamento, RLS, permissões e falhas de conexão. Revisar também LGPD, termos, suporte e resposta a incidentes.

**Status:** integração inicial de corridas e segurança gravada no banco; ainda não homologada para operação comercial.
