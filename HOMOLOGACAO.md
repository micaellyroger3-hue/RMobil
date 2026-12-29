# RMobil — roteiro de homologação

Este documento separa o que existe no protótipo do que precisa ser aprovado antes de abrir o RMobil ao público.

## Regras da homologação

- Usar ambiente de prévia e duas contas distintas: cliente e motorista/entregador.
- Não usar dados ou documentos de terceiros sem autorização.
- Não realizar cobrança real: pagamentos digitais ainda não estão integrados.
- Não colocar o projeto em produção nem divulgar como operação comercial antes de concluir os testes.
- O banco de produção não deve receber migrações experimentais sem backup verificável e plano de reversão.

## 1. Cadastro e acesso

- [ ] Criar conta de cliente, confirmar e-mail e entrar.
- [ ] Sair e entrar novamente; conferir nome, telefone e avatar no cabeçalho.
- [ ] Usar o botão de mostrar/ocultar senha.
- [ ] Solicitar recuperação de senha.
- [ ] Criar conta profissional e enviar dados de veículo e documentos.
- [ ] Confirmar que o profissional não consegue aprovar a própria conta nem ficar online antes da aprovação administrativa.
- [ ] Confirmar que a conta de cliente não acessa telas administrativas.

## 2. Corridas de passageiros

- [ ] Solicitar uma corrida de carro com origem e destino escolhidos na lista de endereços.
- [ ] Repetir com moto.
- [ ] Conferir distância, duração estimada e valor exibido antes de solicitar.
- [ ] Confirmar que o profissional recebe a oferta e vê o ganho indicado.
- [ ] Aceitar a oferta e confirmar que outro profissional não consegue aceitar a mesma corrida.
- [ ] Conferir atualização dos estados e localização no aparelho do cliente.
- [ ] Testar cancelamento e verificar o histórico.

## 3. Entregas

- [ ] Criar entrega com tipo de pacote, descrição, destinatário, telefone e instruções.
- [ ] Conferir coleta e destino no aparelho do entregador.
- [ ] Aceitar, confirmar coleta, iniciar deslocamento e confirmar conclusão.
- [ ] Conferir histórico e divisão estimada entre entregador e plataforma.
- [ ] Validar que a forma de pagamento da entrega ainda não é processada nem persistida no fluxo atual; não considerar pagamento concluído.

## 4. Segurança e privacidade

- [ ] Testar isolamento de dados entre dois clientes.
- [ ] Testar isolamento entre profissionais.
- [ ] Confirmar que documentos privados não são acessíveis por URL pública.
- [ ] Testar contatos de confiança e registro de ocorrência.
- [ ] Confirmar que o botão 190 apenas abre a chamada telefônica; não presume despacho automático.
- [ ] Não marcar PIN de embarque/entrega como pronto: a validação segura no servidor ainda está pendente.
- [ ] Não marcar push em segundo plano como pronto.

## 5. Pagamentos

Nesta versão, dinheiro, Pix e cartão na maquininha são acertos externos. A seleção de cartão salvo e saldo RMobil aparece desabilitada como recurso futuro.

- [ ] Conferir que a interface não promete cobrança dentro do app.
- [ ] Não cadastrar cartões reais nem inserir credenciais no navegador.
- [ ] Implementar Mercado Pago somente após configurar credenciais de teste e webhooks no servidor.
- [ ] Projetar carteira com razão contábil imutável, idempotência, estorno e conciliação antes de permitir saldo pré-pago.
- [ ] Validar regras de repasse e divisão entre plataforma e profissional com a modalidade aprovada pelo provedor.

## 6. Tarifas

A fórmula atual é uma estimativa fixa por modalidade e quilometragem. Ainda não calcula combustível, tempo como componente tarifário, deslocamento até a coleta, demanda dinâmica ou custo real do veículo.

- [ ] Definir parâmetros por cidade e categoria com base em consumo, combustível, manutenção, tempo e margem.
- [ ] Mostrar preço total ao passageiro e valor líquido ao profissional antes do aceite.
- [ ] Definir limites de tarifa dinâmica e regras de alteração/cancelamento.
- [ ] Comparar simulações com trajetos reais de Juiz de Fora antes de publicar tarifas comerciais.

## 7. PWA e conectividade

- [ ] Instalar o PWA no Android e confirmar ícone e abertura em tela cheia.
- [ ] Abrir o app online ao menos uma vez e depois testar carregamento do shell sem internet.
- [ ] Confirmar que o aviso de conexão informa que login, mapas, rotas, ofertas e novas solicitações dependem de internet.
- [ ] Confirmar que o botão de solicitação fica desabilitado offline e que a função também bloqueia a tentativa.
- [ ] Confirmar que o service worker não armazena respostas de autenticação, banco, pagamentos, despacho, mapas ou APIs de terceiros.
- [ ] Confirmar que nenhuma corrida, entrega ou cobrança é declarada concluída offline.
- [ ] Restaurar a internet e verificar que o usuário pode atualizar a tela e consultar o estado real do servidor.
- [ ] Lembrar: modo offline nesta versão significa apenas abertura do shell em cache; não significa operação offline nem sincronização posterior.

## 8. Auditoria do Supabase — verificação de 27/12/2026

A leitura dos alertas do projeto conectado retornou verificações de segurança, desempenho e saúde como concluídas, com avisos que precisam de triagem antes do lançamento:

- [ ] **Proteção contra senhas vazadas desativada** no Auth. Avaliar e habilitar no painel do Supabase antes de abrir cadastro público.
- [ ] **17 funções SECURITY DEFINER acessíveis a usuários autenticados** foram sinalizadas. Isso não prova, por si só, falha explorável: revisar cada função, confirmar validação de identidade e autorização no corpo e limitar EXECUTE conforme o fluxo. Não trocar para SECURITY INVOKER nem revogar permissões em lote sem testar as dependências.
- [ ] **8 políticas RLS com aviso de init plan**: revisar o uso de `(select auth.uid())` para evitar reavaliação por linha, sem mudar a lógica de acesso.
- [ ] **16 ocorrências de políticas permissivas múltiplas**: avaliar sobreposição e consolidar somente quando as regras de acesso permanecerem equivalentes.

A auditoria foi somente de leitura. Nenhuma política, função, configuração de Auth ou tabela foi alterada no banco de produção. O projeto não possui branch de banco disponível nesta conexão; portanto, não executar migrações experimentais diretamente nele.

## 9. Bloqueador crítico encontrado na auditoria de autorização de viagens

A política atual de INSERT em `ride_trips` valida que o usuário autenticado é o cliente, que não atribui motorista e que inicia em `requested`. Ela não restringe os demais campos financeiros enviados pelo navegador.

O código atual envia `estimated_fare` e `payment_method` diretamente pelo cliente. No banco, as constraints permitem `payment_state='paid'` e `payment_method='wallet'`. Portanto, um cliente tecnicamente malicioso poderia tentar gravar uma corrida com preço manipulado ou estado de pagamento falso, mesmo que a interface normal envie `pending`.

**Correção necessária antes de liberar cadastro público:**
- [ ] Criar função/trigger transacional no servidor para recalcular tarifa a partir de distância e modalidade usando a tabela tarifária oficial, nunca confiar no valor do navegador.
- [ ] Forçar `payment_state='pending'` em toda solicitação comum; somente webhook autenticado do provedor pode marcar `paid`.
- [ ] Rejeitar `wallet` enquanto a carteira não existir e estiver conciliada.
- [ ] Calcular ganho do motorista e comissão no servidor, sem aceitar valores financeiros do cliente.
- [ ] Restringir INSERT/UPDATE nas colunas financeiras ou substituir o INSERT direto por RPC validada.
- [ ] Testar com cliente autenticado tentando enviar `payment_state='paid'`, `payment_method='wallet'` e preço adulterado; todas as tentativas devem ser rejeitadas ou normalizadas no servidor.

**Estado:** identificado por inspeção de política, constraints e código frontend; ainda não corrigido. Não foi executada alteração no banco de produção.

## 10. Execução sem custos adicionais até fevereiro

- [ ] Não criar branches pagas do Supabase nem habilitar serviços com cobrança sem aprovação explícita.
- [ ] Não executar migrações no banco principal como substituto de ambiente de testes.
- [ ] Usar a prévia já existente e contas de teste autorizadas; não inserir dados reais de passageiros.
- [ ] Tratar o preço do navegador como estimativa preliminar, nunca como tarifa comercial garantida.
- [ ] Não afirmar que cartão, carteira, cobrança digital ou repasse estão disponíveis até a integração real e a conciliação passarem em testes.
- [ ] Antes de qualquer mudança de banco, exportar backup verificável, guardar SQL de reversão e validar o impacto das políticas RLS.

A prévia de tarifa foi atualizada para explicar que o cálculo atual é fixo por quilometragem e não considera combustível em tempo real, trânsito, demanda ou deslocamento do profissional. Isso melhora a transparência, mas não corrige a validação financeira no servidor.

## 11. Correção de prévia de tarifa — 27/12/2026

- [x] Corrigida a leitura da tabela tarifária na prévia: o total numérico retornado por `quoteCurrentRoute()` não deve ser tratado como objeto com `base`, `perKm` e `min`.
- [ ] Testar Carro, Moto e Entrega com distâncias curtas e longas em Android.
- [ ] Conferir se a prévia muda corretamente ao trocar a modalidade e recalcular a rota.
- [ ] Comparar o valor exibido com o payload enviado, lembrando que o servidor ainda precisa recalcular e validar a tarifa.

A correção é somente de apresentação no frontend. Não corrige a vulnerabilidade de confiar no valor enviado pelo navegador.

## 12. Critério de aprovação

A homologação só é aprovada quando todos os testes críticos de cadastro, autorização, corrida, entrega, isolamento de dados e estados do servidor passarem em dois aparelhos. Pagamentos digitais, PIN, push em segundo plano, tarifas comerciais e offline transacional continuam bloqueadores de lançamento até implementação e testes específicos.

## Pendências conhecidas antes de lançamento

- Integração Mercado Pago em ambiente de teste e depois produção.
- Cartão salvo com tokenização/CVV conforme fluxo do provedor.
- Carteira RMobil com ledger e recarga confirmada por webhook.
- Pagamento e conciliação também para entregas.
- Código de confirmação de coleta/embarque e conclusão validado no servidor.
- Tarifa configurável e justa por carro/moto, com combustível, tempo, busca e demanda.
- Agendamento real de viagens.
- Notificações push em segundo plano.
- Suporte, termos, privacidade/LGPD, seguro e processos operacionais.
- Auditoria das políticas RLS e funções SECURITY DEFINER; os alertas devem ser avaliados individualmente, sem remover proteções necessárias.

## 13. Inspeção complementar da gravação financeira — 27/12/2026

A inspeção somente de leitura do schema e das políticas confirmou os seguintes pontos no projeto conectado:

- A tabela `ride_trips` não possui trigger de INSERT instalado.
- A política `ride_trips_customer_create` verifica apenas `customer_id = auth.uid()`, `driver_id IS NULL` e `state = 'requested'`. Ela não valida `estimated_fare`, `driver_earning`, `platform_earning`, `payment_method` ou `payment_state`.
- Os três campos financeiros (`estimated_fare`, `driver_earning`, `platform_earning`) são obrigatórios no banco; portanto, simplesmente omitir os valores no frontend não é uma correção compatível com o schema atual.
- A função `dispatch_ride` cria ofertas usando o valor de `estimated_fare` gravado e calcula o ganho da oferta como 80% desse valor. Logo, a tarifa adulterada pode contaminar também o valor apresentado ao motorista.
- A tabela tarifária atual do frontend usa referências fixas: Carro R$ 7,00 + R$ 2,20/km (mínimo R$ 7,00) e Moto R$ 4,00 + R$ 1,20/km (mínimo R$ 4,00). São parâmetros preliminares de interface, não uma tabela comercial aprovada.
- A verificação de status do commit `a20aa1cc1746a05758981537fda88636ff0eba4e` retornou Vercel **success**. Isso confirma a etapa de build/deploy reportada pelo provedor, não a homologação funcional nem a correção de segurança no banco.

### Próxima correção técnica proposta (ainda não aplicada)

Preparar uma migração revisável que, no servidor e dentro da mesma transação de INSERT:

1. aceite somente modalidades e meios de pagamento previstos no fluxo atual;
2. rejeite explicitamente `wallet` enquanto a carteira não estiver implementada;
3. calcule novamente a tarifa a partir de `ride_type` e `distance_meters`, ignorando o preço enviado pelo navegador;
4. derive `driver_earning` e `platform_earning` no servidor, com regra de comissão explícita e consistente com o despacho;
5. force `payment_state='pending'` para qualquer solicitação criada pelo cliente;
6. preserve o acesso de leitura e os fluxos existentes de despacho/aceite.

Antes de aplicar essa migração será necessário obter backup verificável, conferir as constraints e permissões completas, validar o comportamento de entregas separadamente e preparar SQL de reversão. O projeto não tem branch de desenvolvimento disponível nesta conexão. **Nenhuma alteração de banco foi feita nesta inspeção.**

### Testes negativos obrigatórios após a implementação em ambiente isolado

- Tentar inserir preço zero, negativo e excessivo: o servidor deve recalcular ou rejeitar conforme regra documentada.
- Tentar enviar `payment_state='paid'`: o registro deve permanecer `pending` ou a tentativa deve ser rejeitada.
- Tentar `payment_method='wallet'`: deve ser rejeitado enquanto a carteira não existir.
- Tentar adulterar `driver_earning` e `platform_earning`: o servidor deve sobrescrever os valores ou rejeitar a operação.
- Confirmar que Carro e Moto legítimos continuam gerando ofertas e que o valor líquido exibido ao profissional corresponde ao valor calculado pelo servidor.
- Confirmar que cliente não consegue alterar campos financeiros após a criação.

## 14. Validações preventivas no formulário de corrida — 27/12/2026

- [x] A solicitação de corrida exige distância de rota numérica, finita e maior que zero.
- [x] A prévia/solicitação é interrompida se a estimativa não for numérica, finita ou positiva.
- [x] A forma de pagamento é validada por lista permitida no formulário: `cash`, `pix` ou `card`.
- [x] O código deixa explícito que essas verificações são apenas de interface e não substituem validação server-side.
- [ ] Repetir testes com rotas reais no Android e confirmar que Carro/Moto continuam solicitando normalmente.
- [ ] Implementar validação financeira autoritativa no banco/RPC antes de lançamento. O navegador ainda envia `estimated_fare` e `payment_state`; portanto, não considerar resolvida a vulnerabilidade de manipulação financeira.

A alteração evita solicitações acidentais com distância/tarifa inválidas e não altera banco, RLS, autenticação, cobrança ou repasse.

## 15. Proteção contra toque duplo e solicitações duplicadas — 27/12/2026

- [x] A função de solicitação usa trava local para impedir duas submissões simultâneas pelo mesmo navegador.
- [x] O botão fica desabilitado e mostra estado de envio durante a operação.
- [x] A trava é liberada em sucesso, retorno antecipado ou exceção, e o botão volta a refletir o estado da conexão.
- [ ] Testar toque repetido rápido em Android e rede lenta, confirmando que apenas uma solicitação é criada.
- [ ] Implementar idempotência no servidor/RPC. A trava no navegador reduz duplicidade acidental, mas não impede repetição por outro dispositivo, aba ou requisição manipulada.

## 16. Estado do botão durante mudanças de conexão — 27/12/2026

- [x] A rotina `updateConnectionState()` agora respeita a trava `tripRequestInProgress` antes de atualizar o botão.
- [x] Eventos de rede (online/offline) durante o envio não reabilitam o botão nem substituem o estado visual de envio.
- [ ] Homologar em Android com alternância Wi-Fi/dados móveis durante o envio e simular resposta lenta/erro de rede.
- [ ] Confirmar que o servidor registra no máximo uma solicitação quando houver repetição de requisição; proteção do navegador não substitui idempotência server-side.

## 17. Compatibilidade das formas de pagamento na solicitação de corrida — 27/12/2026

- [x] Corrigido o mapeamento das opções visíveis no seletor para os valores aceitos pelo schema atual: dinheiro `cash`, Pix `pix`, crédito na maquininha `card`, débito na maquininha `card`.
- [x] Cartão salvo no app e carteira RMobil permanecem desabilitados e não são apresentados como cobranças disponíveis.
- [ ] Homologar no Android as três opções ativas (dinheiro, Pix e cartão na maquininha) com uma solicitação de teste por opção.
- [ ] Confirmar com motorista e passageiro que crédito/débito são acertados diretamente na maquininha, pois não existe captura pelo aplicativo.
- [ ] Entrega segue fluxo próprio via RPC `create_delivery_job`; validar suas regras e meios de acerto separadamente.


## 18. Auditoria do fluxo de entregas, transições e confirmação — 27/12/2026

Inspeção somente de leitura do schema e das RPCs do projeto conectado:

- [x] Confirmado que `delivery_jobs` possui estados, solicitante, entregador, coleta, destino, descrição do pacote, distância, valores, horários de aceite/coleta/conclusão e atualização.
- [x] Confirmado que não existem colunas dedicadas a PIN, hash de PIN, tentativas ou validação de confirmação de coleta/entrega.
- [x] A RPC `advance_delivery_state` confere se o usuário é solicitante ou entregador e restringe as transições por papel e estado.
- [ ] **Bloqueador:** hoje o entregador atribuído pode executar `pickup`, `start` e `complete` sem apresentar um código de confirmação. A autorização por usuário não comprova que o pacote foi entregue ao destinatário correto.
- [ ] Implementar PIN de coleta/entrega no servidor, com hash (nunca PIN em texto puro), validade, limite de tentativas, registro de auditoria e consumo atômico na mesma transação da mudança de estado.
- [ ] Definir separadamente quem recebe e informa cada código: remetente na coleta e destinatário na entrega. Não expor o PIN em histórico, logs, Realtime ou mensagens ao entregador antes da confirmação.
- [ ] Definir regra automática após 18h no servidor, usando fuso horário da operação, sem depender do relógio do aparelho. A regra não deve substituir a confirmação de identidade nem permitir conclusão sem código quando exigido.
- [ ] Testar código correto, incorreto, expirado, reutilizado, excesso de tentativas, usuário não atribuído e duas confirmações simultâneas.
- [ ] Revisar políticas RLS, grants e acesso às tabelas de entregas em separado; manter as RPCs com verificação explícita de identidade e participação. Não revogar EXECUTE em lote.

### Outro ponto financeiro identificado no fluxo de entrega

A RPC `create_delivery_job` valida apenas que o total informado pelo cliente esteja dentro do intervalo aceito e divide esse total em 80% para o entregador e 20% para a plataforma. Ela não recalcula a tarifa a partir da distância e de uma tabela oficial. Portanto, o valor recebido pelo servidor ainda depende da estimativa enviada pelo navegador.

- [ ] Recalcular a tarifa no servidor usando modalidade de entrega, distância e parâmetros tarifários versionados.
- [ ] Derivar os ganhos do entregador e da plataforma no servidor a partir do total validado.
- [ ] Criar testes negativos para preço adulterado, distância inválida, total fora dos limites e tentativa de chamar a RPC para uma entrega de outro usuário.
- [ ] Não aplicar alterações no banco principal sem backup verificável, plano de reversão e ambiente isolado de homologação.

**Estado desta etapa:** auditoria concluída; nenhuma tabela, política, função, permissão ou dado foi alterado no Supabase de produção. A interface não foi alterada para simular PIN. O fluxo atual registra estados, mas a confirmação por PIN e a validação tarifária server-side continuam pendentes e bloqueiam o lançamento.

## 19. Preparação da implementação de PIN e tarifa autoritativa — 27/12/2026

Nova inspeção de leitura identificou detalhes que alteram a preparação da correção:

### Segurança e acesso às entregas
- A tabela `delivery_jobs` guarda endereços, participantes, estados e valores, mas não tem campos de PIN, hash, expiração ou tentativas.
- As políticas RLS atualmente listadas são SELECT para solicitante, entregador atribuído, ofertas próprias e eventos dos participantes. Não há política INSERT/UPDATE direta para clientes nestas tabelas; as alterações operacionais passam pelas RPCs SECURITY DEFINER.
- `advance_delivery_state(uuid,text)` valida solicitante/entregador e estado, mas aceita `pickup`, `start` e `complete` sem segredo de confirmação.
- A correção deve preservar as RPCs e as políticas de leitura existentes, adicionando validação transacional às transições. Não criar escrita direta via cliente.

### Tarifa
- Existe a tabela `pricing_rules` com base, metros incluídos, preço por km, mínimo, cidade e janela de validade.
- A tabela está vazia no banco consultado. Portanto, ainda não há uma regra ativa/versionada para a tarifa de entregas que o servidor possa usar.
- A RPC `create_delivery_job(jsonb,jsonb,text,integer,numeric)` aceita `p_quoted_total` entre R$ 5 e R$ 1.000 e divide o valor 80/20. Ela não consulta `pricing_rules` nem calcula a tarifa pela distância.
- **Não ativar recálculo obrigatório enquanto a tabela estiver vazia**, para não bloquear todas as novas entregas. Primeiro cadastrar e aprovar parâmetros comerciais no painel/admin e homologar o cálculo com trajetos reais; depois tornar o servidor autoritativo.

### Desenho obrigatório antes da migração
1. Criar PIN aleatório de uso único, armazenando apenas hash forte e metadados de expiração/tentativas; nunca gravar PIN em texto puro, em eventos ou logs.
2. PIN de coleta: disponibilizado ao remetente após a criação e exigido na transição `accepted -> pickup`.
3. PIN de recebimento: disponibilizado ao destinatário por canal confirmado (SMS/WhatsApp ou entrega presencial pelo remetente) e exigido em `in_transit -> delivered`. Não presumir integração de mensagens ativa.
4. A exigência adicional após 18:00 deve usar horário do servidor e fuso `America/Sao_Paulo`; antes desse horário o código pode ser opcional conforme configuração, mas nunca permitir concluir uma entrega exigida sem validar o código.
5. Limitar tentativas por entrega e invalidar o PIN após uso, expiração ou excesso de tentativas; bloquear e registrar tentativas sem armazenar o segredo.
6. A validação do PIN, mudança de estado, timestamps e evento de auditoria devem ocorrer na mesma transação com `SELECT ... FOR UPDATE`, evitando duas confirmações simultâneas.
7. Antes de ativar tarifas no servidor, cadastrar regras para modalidade/cidade com início/fim de vigência, distância incluída, preço por km e mínimo. Calcular no servidor a partir de distância confiável e derivar os ganhos do entregador e da plataforma com comissão configurável/versionada.

### Bloqueios de lançamento
- [ ] Aprovar tabela comercial de tarifas e preencher `pricing_rules` em ambiente isolado.
- [ ] Definir como o destinatário recebe o PIN sem expor o código ao entregador antes da entrega.
- [ ] Criar migração revisável, backup verificável e plano de reversão.
- [ ] Homologar fluxo normal antes das 18h e fluxo com PIN obrigatório após as 18h, incluindo fuso horário, expiração, repetição e concorrência.
- [ ] Testar tarifa por distâncias curtas/longas, diferentes cidades e mudança de vigência.
- [ ] Não aplicar no banco principal sem backup, ambiente isolado e aprovação dos parâmetros.

**Estado desta rodada:** somente leitura no Supabase e documentação no GitHub. Nenhum dado, política, função ou tabela do banco foi alterado. Não há integração de SMS/WhatsApp presumida nem tarifa comercial inventada.

## 20. Conferência do estado de migrações e bloqueios — 28/12/2026

- [x] Consultado o histórico de migrações do projeto Supabase conectado: há **16 migrações registradas como aplicadas** até `20261227161636_consolidate_rmobil_auth_signup_trigger`.
- [x] A consulta confirma que não é correto continuar descrevendo o projeto como se tivesse apenas quatro migrações pendentes. O estado deve ser acompanhado pelo histórico real do Supabase.
- [x] Confirmado novamente que `pricing_rules` não possui regra ativa cadastrada (contagem ativa = 0).
- [x] Confirmado que a RPC atual `create_delivery_job` aceita `p_quoted_total` fornecido pelo cliente dentro da faixa R$ 5–R$ 1.000 e calcula 80%/20%; ela não recalcula a tarifa a partir de uma regra ativa.
- [x] Confirmado que `advance_delivery_state` bloqueia transições por usuário/estado, mas não recebe PIN e não valida confirmação de coleta/entrega.
- [ ] Não criar tarifa padrão para Juiz de Fora por suposição. Os valores precisam ser definidos e aprovados com base nos custos reais, distância, tempo, modalidade, combustível, comissão e remuneração mínima do entregador.
- [ ] Não alterar a assinatura das RPCs atuais até mapear e atualizar todos os consumidores no app e nos fluxos de despacho.
- [ ] Próxima implementação deve ser aditiva e compatível: nova estrutura de códigos e nova RPC de confirmação, mantendo as funções antigas até o app novo ser homologado; depois, desativar o caminho antigo em migração separada.
- [ ] Antes de qualquer DDL no Supabase principal: backup restaurável, ambiente isolado ou branch de desenvolvimento, testes automatizados e plano de rollback.

**Resultado desta conferência:** nenhum SQL de escrita executado; nenhuma migração aplicada; nenhum valor comercial inventado. O PR nº 9 permanece aberto em rascunho. O código e a documentação ainda precisam passar por revisão e build antes de qualquer publicação considerada pronta.


## 21. Auditoria do fluxo de confirmação de entrega — 28/12/2026

### Caminho efetivamente usado pelo aplicativo
- A criação chama `create_delivery_job` com coleta, destino, descrição, distância e tarifa calculada no cliente; depois chama `dispatch_delivery_job`.
- As ações do entregador chamam diretamente `advance_delivery_state` com apenas o ID da entrega e a ação (`pickup`, `start` ou `complete`). A interface não solicita nem envia PIN.
- A função atual do banco autoriza coleta, início e conclusão somente com base em usuário atribuído + estado atual. Portanto, a confirmação visual do aplicativo não comprova posse do pacote nem recebimento pelo destinatário.
- A tabela `delivery_jobs` não possui identificador de usuário destinatário. Os dados de destinatário/telefone ficam concatenados na descrição do pacote; não há canal de entrega de segredo ao destinatário implementado nesta branch.

### Decisão de segurança antes de implementar
- Não adicionar PIN apenas no JavaScript: isso seria contornável e não protegeria a operação.
- A correção precisa ser uma RPC transacional no servidor, com códigos aleatórios independentes para coleta e recebimento, armazenamento somente de hash, expiração, limite de tentativas, uso único, bloqueio concorrente e registro de auditoria sem revelar o código.
- Como o destinatário ainda não tem conta/canal verificado, a primeira versão deve entregar os códigos ao solicitante para compartilhamento fora do app; o entregador informa cada código no momento correto. A interface deve deixar explícito que o compartilhamento é manual até existir canal verificado.
- A regra automática após 18h deve usar o horário do servidor em `America/Sao_Paulo`, nunca o relógio do aparelho.
- A RPC antiga não pode continuar permitindo as mesmas transições sem código depois da ativação da proteção. A migração e a troca dos chamadores precisam ser implantadas juntas, com testes de regressão e reversão.

### Limite desta etapa
Nenhuma alteração foi feita no banco principal. Não foi criada uma migração incompleta nem uma validação apenas visual. A implementação permanece bloqueada até existir ambiente isolado/backup restaurável e teste integrado da nova RPC com o fluxo do solicitante e do entregador.

## 22. Revalidação da integração e do PWA — 28/12/2026

### GitHub / Vercel
- [x] PR #9 está aberta, em rascunho, com branch `feature/entrega-experiencia-premium` baseada em `main`.
- [x] Comparação atual: branch 33 commits à frente e 0 atrás de `main`; não há divergência de base no momento da consulta.
- [x] GitHub informa `mergeable=true` nesta consulta; a condição anterior `mergeable=false` não está mais presente.
- [x] Status combinado do commit `0a9193fbf484f5da30bfabb7741a08ec84090a7e`: check Vercel = success.
- [ ] PR permanece em rascunho e não deve ser integrada enquanto PIN, tarifa, pagamentos e demais bloqueios de operação comercial não forem homologados.

### Service Worker / funcionamento offline
- [x] Cache do shell PWA versionado como `rmobil-shell-v23`; instalação pré-carrega `./`, `./index.html` e `./manifest.webmanifest`.
- [x] Na navegação, tenta rede primeiro e usa `index.html` em cache quando offline.
- [x] Não armazena chamadas cross-origin nem caminhos de autenticação/API/REST; não armazena requisições não-GET.
- [x] Cache estático cobre extensões CSS, JS, manifest, imagens, ícones e fontes.
- [ ] Homologar instalação e atualização do PWA no Motorola/Android: instalar, abrir online, atualizar versão, fechar/abrir, ativar modo avião e confirmar shell e mensagem offline.
- [ ] Confirmar que nenhuma tela sugere que corrida, entrega, localização em tempo real ou pagamento possa ser concluído sem internet. O cache é apenas do shell; não existe fila offline transacional.

### Resultado
A branch está tecnicamente integrável em relação à base e o check Vercel consultado está verde, mas isso não equivale a homologação funcional nem a autorização de lançamento. Nenhum merge foi executado e nenhum dado ou schema do Supabase foi alterado nesta verificação.

## 23. Verificação final da PR e PWA — 28/12/2026 14:30 BRT

- [x] PR #9 consultada novamente: aberta, em rascunho e `mergeable=true`.
- [x] Comparação com `main`: 34 commits à frente e 0 atrás. Arquivos alterados nesta PR: `HOMOLOGACAO.md`, `index.html` e `sw.js`.
- [x] Commit atual consultado: `2cf8812b9102f577407ffd12e50ddde0be2b06f4`; status do Vercel = `success`.
- [x] Nenhum workflow de GitHub Actions foi retornado para esse SHA/evento `pull_request`; o check verde observado é o status externo do Vercel, não uma suíte de testes funcionais.
- [x] Revisado o Service Worker v23: cache de shell/estáticos same-origin, sem cache de chamadas de autenticação, banco, pagamentos ou APIs; fallback de navegação offline.
- [ ] O comportamento foi apenas inspecionado no código; instalação/atualização/modo avião ainda precisa de teste real no Android.
- [ ] Não existe sincronização offline transacional. Corridas, entregas, localização e pagamentos continuam exigindo conexão.
- [ ] O PWA não deve ser considerado aprovado apenas pelo status Vercel: falta validar autenticação, mapas, solicitação, atualização e recuperação da conexão em aparelho físico.

**Resultado:** PR integrável segundo o estado atual do GitHub, mas mantida em rascunho por decisão de segurança. Nenhum merge, deploy manual ou alteração no Supabase foi executado nesta verificação.

## 24. Demonstração dos três perfis e DRE operacional — 28/12/2026

### 1) Motorista / entregador
1. Abre Conta > Quero dirigir.
2. Cria conta com nome, telefone, e-mail e senha (mínimo 8 caracteres).
3. Entra e abre a área profissional.
4. Preenche veículo (carro ou moto), placa, marca, modelo e cor.
5. Anexa CNH e CRLV em JPG/PNG/PDF, até 8 MB cada.
6. O sistema grava o perfil com estado `pending`, envia os documentos ao bucket privado `driver-documents` e registra o cadastro de entregador.
7. O profissional aguarda análise; não pode ficar online até a aprovação do veículo e dos dois documentos.
8. Após aprovação, permite ativar disponibilidade/GPS e receber ofertas de corrida e entrega.

### 2) Cliente
1. Abre Conta > Sou cliente, cria conta e confirma o e-mail quando solicitado.
2. Informa origem e destino, seleciona Corrida (carro/moto) ou Entrega.
3. Para entrega, preenche tipo/descrição do pacote, destinatário, telefone e instruções.
4. Escolhe meio de pagamento atualmente disponível no fluxo (dinheiro, Pix ou cartão na maquininha).
5. Confirma; o app grava a solicitação e chama a RPC de despacho.
6. Acompanha o estado, o profissional atribuído e a localização quando o profissional compartilha GPS.
7. Limitações: cartão salvo, carteira pré-paga, Mercado Pago, confirmação por PIN e cobrança digital ainda não estão integrados. A tarifa é estimativa do cliente; falta cálculo comercial autoritativo no servidor.

### 3) Proprietário
1. Abre Conta > Acesso restrito do proprietário e entra com a conta autorizada.
2. Se ainda não houver papel administrativo, solicita acesso; o painel só aparece depois de aprovação por administrador já autorizado.
3. O painel mostra motoristas pendentes, profissionais com localização recente, corridas ativas, pedidos de acesso do proprietário e documentos pendentes.
4. A aprovação do motorista exige CNH e CRLV já aprovados.

### DRE operacional acrescentada nesta branch
- [x] O painel agora apresenta receita bruta movimentada em viagens concluídas e entregas finalizadas, repasses previstos a motoristas/entregadores, receita da plataforma registrada e contagem de registros que ainda precisam de conciliação.
- [x] A consulta considera `ride_trips` concluídas e `delivery_jobs` entregues, somando os campos gravados em cada operação.
- [ ] Isto é **DRE operacional preliminar**, não DRE contábil completa. O schema atual não possui razão/centro de custo com lançamentos de despesas, tributos, estornos, taxas de adquirência, conciliação ou pagamentos efetivamente liquidados.
- [ ] Não exibir lucro líquido como zero nem inferi-lo a partir da comissão. Para uma DRE completa, criar módulo de lançamentos de despesas/receitas, competência versus caixa, plano de contas, categorias, conciliação e trilha de auditoria, com migração e RLS próprias.

### Homologação
- Estado atual consultado: 2 viagens de teste no banco, nenhuma concluída; 0 entregas; 0 motoristas cadastrados; 0 documentos aprovados; 0 regras de tarifa ativas.
- O painel DRE deve mostrar zero com a indicação de base vazia, sem criar transações artificiais.
- [ ] Testar três contas separadas (cliente, motorista e proprietário) em aparelhos/sessões distintos.
- [ ] Testar upload e aprovação de documentos, disponibilidade GPS, despacho, aceite, corrida concluída, entrega concluída e valores do painel.
- [ ] Testar a DRE com dados de homologação identificados, sem misturar com produção.
- Nenhuma migração ou escrita de dados foi executada no Supabase nesta etapa.

## 25. Correção do mapa — 29/12/2026

- [x] Corrigida a camada do mapa principal: antes apontava para `tile.openstreetmap.org` com subdomínios `a,b,c,d`, embora a atribuição declarasse CARTO. Isso podia gerar falha em parte dos tiles e quadrados vazios.
- [x] Mapa principal e mapa de acompanhamento agora usam CARTO Voyager, com atribuição correta a OpenStreetMap/CARTO.
- [x] Desativado `detectRetina` para evitar requisições de tiles em resolução ampliada desnecessárias em aparelhos móveis.
- [x] Adicionado fallback automático para tiles padrão do OpenStreetMap após três erros de tile no provedor primário.
- [ ] Ainda é necessário validar visualmente em Android, em rede móvel e Wi-Fi; bloqueios de DNS, rede ou limite do provedor externo podem continuar impedindo tiles.
- [ ] Não foi integrado Google Maps/Mapbox: ambos podem exigir chave e cobrança. A alternativa escolhida evita introduzir custo obrigatório nesta etapa.
- [ ] Mercado Pago: não foi conectada conta nem armazenado token. A conexão real exige credenciais OAuth/token privado e webhook configurados em segredo no backend; nunca inserir access token no HTML, GitHub ou conversa.

## 26. Busca por estabelecimentos e pontos de referência — 29/12/2026

- [x] Busca de origem/destino ampliada para consultar nomes digitados de estabelecimentos e POIs sem depender exclusivamente de rua e número.
- [x] Photon recebe variações da consulta: texto + cidade/UF, texto + Juiz de Fora/MG e texto original; busca até 12 resultados por consulta, com limite de tentativas para evitar chamadas excessivas.
- [x] Nominatim recebe consulta textual e variante com Juiz de Fora/MG, além da busca anterior com cidade completa.
- [x] Campos orientam o usuário a informar nome de comércio, empresa, ponto de referência ou endereço.
- [ ] Validar no aparelho a busca por “Nosso Pão de Queijo”, “Geralfix” e outros estabelecimentos locais; a existência e qualidade do resultado dependem dos dados públicos do Photon/OpenStreetMap.
- [ ] Se um comércio não estiver cadastrado nos provedores cartográficos, oferecer seleção manual do ponto no mapa e complemento de referência (ex.: “em frente à loja”), sem inventar coordenadas.
- [ ] A busca ainda usa Juiz de Fora/MG como área padrão; localização atual do usuário e bairros/cidades alternativos precisam de teste e possível ajuste.

## 26. Busca de origem/destino por estabelecimento e ponto de referência — 29/12/2026

- [x] Busca Photon agora consulta primeiro o texto exato digitado, sem obrigar o usuário a informar rua ou bairro; em seguida amplia a consulta para Juiz de Fora/MG.
- [x] Aumentado o limite de resultados do Photon para 20 por consulta.
- [x] Resultado preserva nome do estabelecimento, rua/número e bairro/cidade quando fornecidos pelo geocodificador.
- [x] Campos de origem/destino orientam explicitamente que o usuário pode digitar comércio, empresa, loja, ponto conhecido ou endereço.
- [ ] Homologar com locais reais de Juiz de Fora: pesquisar “Nosso Pão de Queijo”, “Geralfix” e outros estabelecimentos; confirmar que o resultado selecionado aponta para a entrada correta no mapa.
- [ ] A cobertura depende dos dados do Photon/OpenStreetMap. Estabelecimentos não cadastrados ou com nome divergente podem não aparecer; nesse caso, usuário deve poder selecionar o ponto no mapa ou usar GPS/rua como referência.
- [ ] Antes de confirmar a corrida, validar visualmente o marcador de origem e destino; não presumir que resultado por nome identifica automaticamente a porta correta.

## 27. Seleção manual de origem/destino no mapa — 29/12/2026

- [x] Quando Photon/Nominatim não encontra o nome do comércio, a mensagem agora explica que o local pode não estar cadastrado e oferece alternativas, sem exigir nome de rua.
- [x] Incluídos controles “Marcar origem no mapa” e “Marcar destino no mapa”.
- [x] Toque no mapa grava latitude/longitude no campo selecionado, atualiza os marcadores e calcula a rota quando os dois pontos estiverem definidos.
- [x] Controles dimensionados para telas pequenas e mantidos interativos sobre a camada do mapa.
- [ ] Testar em Android: pesquisar “Nosso Pão de Queijo” e “Geralfix”; se não houver resultado, marcar origem/destino no mapa e solicitar rota.
- [ ] Confirmar em homologação que o pedido enviado ao backend persiste as coordenadas selecionadas manualmente, e que os pontos exibidos correspondem ao local real.
- [ ] Busca de estabelecimento continua dependente da cobertura do Photon/OpenStreetMap; para cobertura comercial consistente será necessária fonte de Places dedicada (com credenciais e limites/custos avaliados).

## 28. Busca rápida e resultados próximos — 29/12/2026

- [x] A busca começa a consultar com 2 caracteres, com debounce reduzido para 260 ms.
- [x] Photon recebe coordenadas de referência para priorizar estabelecimentos próximos.
- [x] Quando o passageiro compartilha GPS pelo botão de localização, a busca usa essa posição como centro; sem GPS, usa o centro de Juiz de Fora como referência inicial.
- [x] Resultados são ordenados por distância aproximada, preservando prioridade para número de endereço exato.
- [x] Sugestões mostram distância aproximada (“metros/km de você”) para diferenciar filiais como Bahamas Teixeira, Santa Luzia e Benfica.
- [x] Cache da busca considera a área aproximada para não reaproveitar ranking de outra região.
- [ ] Testar digitação progressiva “BAH”, “BAHAMAS” e “SUPERMERCADO BH” em bairros distintos de Juiz de Fora, verificando filiais próximas e nomes comerciais.
- [ ] Confirmar que resultados comerciais vêm com nome e endereço corretos; distância é aproximação em linha reta, não tempo de viagem.
- [ ] O catálogo continua limitado à cobertura de OpenStreetMap/Photon. Uma base comercial dedicada pode ampliar resultados, mas requer avaliar custo, licença e chave de API.

## 29. Validação estática automatizada e priorização de busca — 29/12/2026

- [x] Busca incremental mantém início com 2 caracteres e debounce de 180 ms.
- [x] Ordenação prioriza correspondência do nome e proximidade da posição de referência, usando número exato como critério posterior.
- [x] Adicionado `scripts/validate.mjs`: valida sintaxe dos scripts inline, estrutura mínima do manifest, regras básicas do Service Worker e ausência de tokens privados conhecidos no HTML.
- [x] Adicionado workflow GitHub Actions `.github/workflows/validate.yml` para executar a validação em push, pull request e manualmente.
- [ ] Aguardar conclusão do workflow na branch e corrigir eventuais falhas.
- [ ] Validação estática não substitui testes de navegador, Android, Supabase/RLS, mapas, localização, despacho, pagamentos ou testes de ponta a ponta.
- [ ] PR #9 continua divergente de `main` (58 commits à frente, 2 atrás), em rascunho e sem merge. Não publicar na produção antes de reconciliar os dois commits da base e repetir todos os checks.
- [ ] O status verde do Vercel refere-se ao deployment associado ao commit da branch; não confirma a aprovação funcional do aplicativo.
- [ ] Nenhuma migração ou alteração de dados foi aplicada ao Supabase de produção nesta etapa.

## 30. Cadastro de entregadores não motorizados — 29/12/2026

- [x] Formulário do profissional oferece carro, moto, bicicleta, patinete e patins.
- [x] Campos de placa e documentos CNH/CRLV passam a ser exigidos somente para carro e moto.
- [x] Bicicleta/patinete/patins permitem cadastro sem placa; marca/modelo/equipamento são opcionais, mas ao menos uma descrição é exigida.
- [x] A chamada `register_courier` recebe o tipo selecionado e mantém o cadastro pendente de aprovação.
- [x] JavaScript inline validado por compilação sintática.
- [ ] Aplicar a migração `20261229123000_courier_non_motorized_modes.sql` no Supabase após backup/ambiente de homologação. Ela amplia o CHECK de `driver_vehicle_profiles.vehicle_type` e atualiza `register_courier` para aceitar `scooter` e `skates`.
- [ ] Testar cadastro real dos cinco tipos, aprovação administrativa, disponibilidade online, recebimento e aceite de entrega.
- [ ] O recurso ainda não deve ser anunciado como ativo na produção até a migração ser aplicada e o fluxo ser homologado.
## 31. Modalidades não motorizadas — aplicadas no Supabase de produção — 29/12/2026

- [x] Migração `20261229143716_add_non_motorized_courier_modes` aplicada ao projeto RMobil.
- [x] Constraint de `driver_vehicle_profiles.vehicle_type` agora aceita `car`, `motorcycle`, `bicycle`, `scooter`, `skates` e `walking`.
- [x] RPC `register_courier(text,text)` mantém autenticação obrigatória, perfil pendente e autorização de função existente; agora aceita `scooter` e `skates` além de carro, moto, bicicleta e a pé.
- [x] Constraint e definição da RPC conferidas após a migração.
- [ ] Testar com sessão autenticada real o cadastro e aprovação de bicicleta, patinete e patins. Não há sessão de teste de usuário disponível nesta execução.
- [ ] Publicar/atualizar frontend e homologar o fluxo completo no Android.
## 32. Acesso privado RMobil Gestão — 29/12/2026

- [x] Removida a opção pública explícita “Sou proprietário” da tela de escolha de conta.
- [x] Criada entrada discreta “Acesso da equipe” no perfil, sem expor a função de proprietário aos clientes.
- [x] Login administrativo separado do cadastro público: a tela não permite criar novas contas administrativas.
- [x] Após login, o frontend consulta a função `admin` em `user_roles`; sem essa função, encerra a sessão e nega o painel.
- [x] RLS existente verificada: leitura das funções do próprio usuário; gestão de perfis/documentos e solicitações de acesso restrita à função `admin`.
- [x] Sintaxe JavaScript inline validada após a alteração.
- [ ] Conta `rmobil.oficial@gmail.com` existe no Auth, mas ainda está sem confirmação de e-mail; não foi concedida função administrativa.
- [ ] Após confirmar o e-mail, atribuir `admin` ao UUID confirmado e testar login, bloqueio de cliente/motorista e acesso ao painel.
- [ ] Publicar somente após reconciliar a divergência da PR #9 com `main` e concluir homologação.
## Portal privado RMobil Gestão — 29/12/2026

- [x] Criado `gestao.html` em branch de desenvolvimento, separado da navegação pública.
- [x] Acesso somente por login existente (não há cadastro público de proprietário na página).
- [x] Verificação de `user_roles.role = admin` antes de exibir o painel; sessão sem autorização é encerrada.
- [x] Painel com fila de profissionais, documentos e solicitações de acesso, respeitando RLS do Supabase.
- [x] Ações de aprovação/recusa protegidas por autenticação e políticas/RPC administrativas existentes.
- [x] JavaScript da página validado sintaticamente.
- [ ] Publicar após reconciliar a branch com `main` e passar CI/homologação.
- [ ] Confirmar controle da conta `rmobil.oficial@gmail.com` (e-mail ainda não confirmado no Auth); somente depois conceder a role `admin`.
- [ ] Testar login autorizado e negado, aprovação de ciclista, motociclista e documentos em contas de teste.
