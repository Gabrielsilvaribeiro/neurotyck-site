# CorteAgenda PRO

Sistema de agendamentos para **uma barbearia**, com múltiplos barbeiros, horários independentes, remarcação/cancelamento e painel administrativo.

## Estado deste repositório

**Preparação para migração — código completo ainda não enviado.**

A base de referência é a versão **CorteAgenda PRO v5.4**, auditada localmente, com 53 testes automatizados aprovados na revisão anterior. Essa contagem não significa que a implantação em produção esteja validada.

Este repositório foi reaproveitado por autorização do proprietário. O nome histórico `neurotyck-site` permanece até uma possível renomeação no GitHub.

### Para concluir a migração

1. Importar os arquivos do pacote `CorteAgenda_PRO_v5_4_AUDITADO.zip` para a raiz deste repositório (não enviar o ZIP contendo dados ou segredos por engano).
2. Verificar se não existem `.env` real, chaves privadas, senhas, bancos `.db`, backups ou dados pessoais nos arquivos staged.
3. Rodar os testes (`python -m pytest -q`) e o verificador de pré-publicação contidos no pacote.
4. **Tornar o repositório privado** se desejar restringir o acesso ao código: atualmente ele é **público**.
5. Configurar uma hospedagem HTTPS e um disco persistente para SQLite; validar credenciais de produção e backups externos antes de aceitar agendamentos reais.

**Importante:** esta configuração não publica o site, não cria um serviço no Render e não ativa cobrança. Não apontar uma hospedagem para este repositório enquanto a migração do código não for concluída.
