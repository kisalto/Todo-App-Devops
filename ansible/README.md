# Ansible — ToDo App

Configura as duas VMs criadas pelo Terraform (`terraform/`) e sobe o ToDo App com o banco isolado.

| Play | Hosts | Roles |
| --- | --- | --- |
| Base comum | todas | `os_updates`, `packages`, `docker` |
| Banco | `db` | `mongo_volume` (disco EBS), `mongo` (usuário da app + dados de demo), `backup` (S3 + cron + teste de restore) |
| Aplicação | `app` | `app` (swap, build das imagens, API, frontend e Caddy) |

```text
Internet ──80/443──> Caddy ──> frontend (Nginx/React) ──/todos──> backend (API) ──IP privado:27017──> MongoDB
                     └──────────────── VM app ────────────────────────────────┘                     └─ VM db ─┘
```

## Como as imagens são obtidas

O repositório ainda não publica imagens em registry. A role `app` clona o repo na versão `app_git_ref`
e constrói `todo-app-backend:<docker_tag>` e `todo-app-frontend:<docker_tag>` com os Dockerfiles de
`backend/` e `frontend/`. Se a imagem com aquela tag já existe, não reconstrói.
O MongoDB usa a imagem oficial `mongo:7.0`, e o `init-mongo.js` do repo virou template
(agora também cria o usuário próprio da aplicação).

## Pré-requisitos

- `terraform apply` feito na pasta `terraform/`.
- Chave privada da key pair `todoapp-key` (variável `key_name` do Terraform).
- Ansible instalado + coleções: `ansible-galaxy collection install -r ansible/requirements.yml`
- Senhas do Mongo em variáveis de ambiente (na pipeline: GitHub Secrets):

```bash
export MONGO_ROOT_PASSWORD='...'
export MONGO_APP_PASSWORD='...'
```

## Executar

```bash
# na raiz do repositório
./ansible/gerar-inventario.sh ~/.ssh/todoapp-key.pem

cd ansible
ansible-playbook playbook.yml \
  -e environment_name=dev \
  -e docker_tag=v1.0.0 \
  -e update_os=false \
  -e extra_packages="curl,git,unzip" \
  -e backup_bucket="$(terraform -chdir=../terraform output -raw backup_bucket)"
```

No fim, o playbook testa `https://<ip-com-traços>.sslip.io/todos` e mostra a URL.

## Parâmetros

| Parâmetro | Padrão | O que altera |
| --- | --- | --- |
| `environment_name` | dev | Identificação do ambiente |
| `update_os` | false | `true` aplica `apt dist-upgrade` (e reinicia se o kernel pedir) |
| `extra_packages` | "" | Pacotes adicionais, separados por vírgula |
| `docker_image` | todo-app | Prefixo das imagens construídas |
| `docker_tag` | v1.0.0 | Versão das imagens; outra tag = nova versão / rollback |
| `app_git_ref` | main | Branch, tag ou commit do código usado no build |
| `enable_https` | true | `false` serve só HTTP na porta 80 |
| `backup_bucket` | — | Bucket criado pelo Terraform (obrigatório) |
| `run_backup_now` | false | `true` executa um backup na hora |
| `run_restore_test` + `restore_object` | false | Restaura um backup em banco isolado (ACE-07) |

## Rotinas

| Rotina | Comando |
| --- | --- |
| Atualizar versão | `-e docker_tag=v1.0.1 -e app_git_ref=main` |
| Rollback | rodar com a `docker_tag` anterior (a imagem antiga continua na VM) |
| Backup agora | `--limit db -e run_backup_now=true` |
| Teste de restore | `--limit db -e run_restore_test=true -e restore_object=mongo/todo-app-AAAAMMDD-HHMMSS.archive.gz` |
| Ver saúde | `ssh ubuntu@<ip> docker ps` (coluna STATUS mostra `healthy`) |
| Logs | `ssh ubuntu@<ip> docker logs backend` |

## Idempotência (Cenário 3)

Reexecutar com os mesmos parâmetros deve terminar com `changed=0`:
`apt state=present`, `filesystem` sem `force`, `mount`, `cron`, `git`, build só se a tag não existe e
`docker_container` só recriando quando imagem ou configuração mudam.
O disco do Mongo nunca é reformatado e o `init-mongo.js` só roda com o diretório de dados vazio,
então nenhuma reexecução apaga tarefas.
