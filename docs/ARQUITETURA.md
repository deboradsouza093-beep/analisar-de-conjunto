# Arquitetura do Sistema

## Organizacao modular

| Modulo | Funcao |
|--------|--------|
| `common.[ch]` | Limites globais, configuracoes e buffer dinamico `StrBuf` |
| `utf8.[ch]` | Validacao estrita de UTF-8, decodificacao e contagem de codepoints |
| `platform.[ch]` | Adaptacao de terminal (UTF-8 no Windows, limpeza de tela, pausa e diretorios) |
| `logger.[ch]` | Gravacao de eventos com timestamp em `registros/execucao.log` |
| `greek.[ch]` | Mapeamento das 24 letras gregas e conversao por nome |
| `set.[ch]` | Estrutura de conjunto, normalizacao, parser, merge sort, buscas e operacoes |
| `venn.[ch]` | Renderizacao do diagrama de Venn em texto alinhado por codepoints |
| `import.[ch]` | Leitura de conjuntos a partir de arquivos TXT e CSV |
| `expr.[ch]` | Parser de descida recursiva para expressoes matematicas `f(x)` |
| `relation.[ch]` | Relacoes binarias, propriedades, classes de equivalencia e classificacao de funcoes |
| `report.[ch]` | Acumulador de resultados da sessao |
| `export.[ch]` | Geradores nativos para TXT, CSV, XLSX, HTML, JSON e PDF |
| `input.[ch]` | Leitura interativa com validacao de entrada |
| `menus.[ch]` | Controle da sessao e navegacao pelos menus |

## Decisoes tecnicas

1. **Normalizacao de elementos:** valores numericos sao convertidos para formato canonico (`%.12g`) e textos permanecem em UTF-8 valido.
2. **Ordenacao:** merge sort recursivo estavel ordenando numeros por valor numerico antes de strings por ordem de codepoints.
3. **Exportacao sem dependencias:** arquivos `.xlsx` sao montados diretamente como ZIP (metodo Store + CRC-32) e arquivos `.pdf` utilizam fontes padrao Courier e Symbol.
