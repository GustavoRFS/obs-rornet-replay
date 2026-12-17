# Cortes Rornet Replay

Script Lua para OBS Studio. O atalho salva o Replay Buffer e define como padrão a duração de 30 segundos no perfil atual do OBS. O script funciona em Windows e Linux, sem binário específico de arquitetura.

## Instalação manual

1. Extraia o pacote em uma pasta permanente.
2. No OBS, abra **Ferramentas → Scripts**, clique em **+** e selecione `src/rornet-replay.lua`.
3. Nas propriedades do script, escolha a duração desejada. O padrão é **30 segundos**.
4. Em **Pasta de gravações e replays**, escolha onde salvar os arquivos. Essa pasta também é usada pelas gravações do perfil OBS.
5. Em **Configurações → Saída**, ative o Replay Buffer. O script grava as configurações no perfil ativo.
6. Se o Replay Buffer já estava iniciado, pare e inicie-o novamente para aplicar as alterações. Não é necessário reiniciar o OBS.
7. Em **Configurações → Teclas de atalho**, escolha uma tecla para **Cortes Rornet: salvar replay**.

## Build

- `build-release.sh` gera o pacote público `dist/rornet-replay.zip`.
- Os pacotes são montados no container Debian do Ligma.
