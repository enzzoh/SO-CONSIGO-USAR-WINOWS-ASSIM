# Otimizar Windows (politicas de grupo)

Script que aplica, via registro, as politicas de grupo mostradas no video
[SO CONSIGO USAR O WINDOWS 11 ASSIM!](https://www.youtube.com/watch?v=kQM-iv7TQz0) (canal 1155 do ET).
Nao precisa do gpedit, entao funciona ate no Windows Home.

## Versoes suportadas
Windows 10 e 11: Home, Pro, Enterprise, LTSC e IoT Enterprise LTSC.
O script detecta a versao sozinho:
- **Windows 11:** desliga widgets, Click to Do e a pesquisa com IA nas Configuracoes.
- **Windows 10:** desliga Noticias e interesses (equivalente aos widgets).

## Como usar
1. Baixe a pasta.
2. Duplo clique em `aplicar.bat` e aceite o pedido de administrador.
3. Reinicie o PC.

Para voltar ao que era antes: `desfazer.bat`. Ele usa o `politicas-backup.csv`
criado na primeira execucao, entao nao apague esse arquivo.

## O que muda
Telemetria, compatibilidade de apps, conteudo de nuvem, localizacao e sensores,
atualizacao automatica da Loja, pre-carregamento do Edge, pesquisa na nuvem,
apps em segundo plano, relatorio de erros, sincronizacao de configuracoes,
Windows Update (so avisa, nao instala sozinho), historico de documentos,
ID de anuncio e historico de atividades. Lista completa e comentada no `.ps1`.

Para pular um item, coloque `#` no inicio da linha dele no `.ps1`.

## Avisos
- **Windows Update:** passa a so avisar, e as notificacoes ficam ocultas. Abra o
  Windows Update de vez em quando para nao ficar sem correcoes de seguranca.
- **Jogos/programas antigos** podem quebrar com `DisableEngine`.
- **Tablet ou 2 em 1** com giroscopio: comente `DisableSensors`.
- **Home/Pro:** a telemetria nao zera, so vai ao minimo que a edicao permite.
- No gpedit as politicas continuam aparecendo como "Nao configurado".
- Crie um ponto de restauracao antes. Use por sua conta e risco.
