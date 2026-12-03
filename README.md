# 🥚 ROE Script — Roube Um Ovo Premium

**Versão:** 1.0.0  
**Executor:** Delta Android  
**Jogo:** Roube Um Ovo (Roblox)

---

## 📁 Estrutura dos Arquivos

```
roube-um-ovo/
├── loader.lua              ← EXECUTE ESTE NO DELTA
├── principal.lua
├── interface.lua
├── login.lua
├── buscar_ovos.lua
├── raridades.lua
├── voo.lua
├── ciclo_automatico.lua
├── mutacoes.lua
├── ovos.lua
├── pets.lua
├── vendas.lua
├── esp.lua
├── melhorias.lua
├── servidor.lua
├── configuracoes.lua
└── README.md
```

---

## 🚀 Como Instalar no GitHub

1. Acesse [github.com](https://github.com) e faça login
2. Clique em **New repository**
3. Nome: `roube-um-ovo`
4. Marque como **Public**
5. Clique em **Create repository**
6. Clique em **uploading an existing file**
7. Arraste TODOS os arquivos desta pasta
8. Clique em **Commit changes**

---

## ⚙️ Configurar o Loader

Após fazer upload no GitHub:

1. Abra o arquivo `loader.lua` no GitHub
2. Clique no ícone de lápis (editar)
3. Substitua `SEU_USUARIO` pelo seu usuário do GitHub
4. Substitua `SEU_REPOSITORIO` pelo nome do repositório (ex: `roube-um-ovo`)
5. Clique em **Commit changes**

---

## 📱 Como Usar no Delta (Android)

1. Entre no jogo **Roube Um Ovo** no Roblox
2. Abra o **Delta Executor**
3. Cole o seguinte código no Delta:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/SEU_USUARIO/roube-um-ovo/main/loader.lua"))()
```

> ⚠️ Substitua `SEU_USUARIO` pelo seu usuário do GitHub antes de executar.

---

## 🔑 Chave de Acesso

```
RYANLINDINHA67
```

---

## 📋 Abas Disponíveis

| # | Aba | Função |
|---|-----|--------|
| 1 | Principal | Automações gerais |
| 2 | Buscar Ovos | Busca por raridade |
| 3 | Raridades | Filtros de raridade |
| 4 | Mutações | Filtro de mutações |
| 5 | Tamanho e Peso | Filtros físicos |
| 6 | Ovos e Chocagem | Gerenciar ovos |
| 7 | Pets | Gerenciar pets |
| 8 | Vendas | Venda automática |
| 9 | ESP de Ovos | Radar de ovos |
| 10 | ESP de Jogadores | Radar de jogadores |
| 11 | Melhorias | Upgrades automáticos |
| 12 | Servidor | Trocar servidor |
| 13 | Movimentação | Velocidade e voo |
| 14 | Configurações | Ajustes gerais |
| 15 | Status | Monitoramento |

---

## ⚠️ Notas Técnicas

- O script detecta ovos dinamicamente no Workspace
- RemoteEvents são identificados automaticamente
- Funções que dependem do servidor indicam a limitação na aba Status
- Velocidade inicial de voo: 35 unidades (ajustável)
- Compatível com Delta no Android

