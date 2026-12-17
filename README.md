# Cortes Rornet Replay

Script Lua para OBS Studio. O atalho salva o Replay Buffer e define como padrão a duração de 30 segundos no perfil atual do OBS. O script funciona em Windows e Linux, sem binário específico de arquitetura.

## Instalação manual

1. Extraia o pacote em uma pasta permanente.
2. No OBS, abra **Ferramentas → Scripts**, clique em **+** e selecione `src/rornet-replay.lua`.
3. Nas propriedades do script, escolha a duração desejada. O padrão é **30 segundos**.
4. Em **Configurações → Saída**, ative o Replay Buffer. O script grava a duração escolhida no perfil ativo.
5. Se o Replay Buffer já estava iniciado, pare e inicie-o novamente para aplicar a configuração. Não é necessário reiniciar o OBS.
6. Em **Configurações → Teclas de atalho**, escolha uma tecla para **Cortes Rornet: salvar replay**.

## Instalador para Windows

Extraia `CortesRornet-Installer.zip` e execute `Instalar.cmd`. O instalador copia os arquivos para `%APPDATA%\obs-studio\scripts\CortesRornet`. Depois, carregue `rornet-replay.lua` uma vez em **Ferramentas → Scripts** no OBS. Não é necessário reiniciar o OBS.

## Build

- `build-release.sh` gera o pacote público `dist/rornet-replay.zip`.
- `build-installer.sh` gera `dist/CortesRornet-Installer.zip` para instalação local.
- Os pacotes são montados no container Debian do Ligma.
