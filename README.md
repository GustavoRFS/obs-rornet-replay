# Cortes Rornet Replay

Script Lua para OBS Studio. Um atalho salva o replay buffer e, em 10% das vezes, coloca `video.mp4` por 1 segundo sobre a cena ativa. O arquivo de vídeo fica fora do pacote e do repositório.

## Requisitos

- OBS Studio com suporte a scripts Lua (OBS 28 ou mais recente recomendado).
- Replay Buffer ativado no OBS e configurado para **30 segundos**.
- Um arquivo `video.mp4` ao lado de `rornet-replay.lua`, ou outro caminho selecionado nas propriedades do script.

O script usa o Replay Buffer do OBS. Para garantir um clipe de 30 segundos, abra **Configurações → Saída → Replay Buffer**, ative-o e defina o tempo máximo do replay para **30 s**. Inicie o Replay Buffer antes de usar o atalho e aguarde 30 segundos para preencher o buffer.

## Instalação

1. Baixe `rornet-replay.zip` na página de Releases e extraia o arquivo.
2. Mantenha `rornet-replay.lua` e seu `video.mp4` na mesma pasta. O ZIP não contém vídeo.
3. No OBS, abra **Ferramentas → Scripts**, clique em `+` e selecione `rornet-replay.lua`.
4. Na lista de scripts, confirme o caminho do arquivo de vídeo. Você também pode escolher `video.mp4` nas propriedades do script.
5. Abra **Configurações → Teclas de atalho** e defina uma tecla para **Cortes Rornet: salvar replay e sortear vídeo**.
6. Ative o Replay Buffer. Ao apertar a tecla, o OBS salva o replay e o script faz o sorteio de 10%; quando sorteado, o vídeo aparece na cena ativa por 1 segundo e é ocultado e parado.

O script é Lua e pode ser usado nas versões Windows e Linux do OBS; não há binário nativo nem dependência de arquitetura. O pacote é montado no container Debian do Ligma.

## Arquivos

- `rornet-replay.lua` — script do OBS.
- `build-release.sh` — cria `dist/rornet-replay.zip` sem incluir `video.mp4`.

## Limitações

- O replay salvo respeita as configurações do Replay Buffer do OBS. Configure 30 s conforme os passos acima.
- Se o Replay Buffer estiver desligado, o atalho não salva nem inicia o sorteio.
- O vídeo cobre a tela inteira por 1 segundo. Ele é adicionado à cena ativa como uma fonte de mídia oculta após o término.
