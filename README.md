# Analisador de Conjuntos

Aplicacao de terminal escrita em C (padrao C11/GNU, sem bibliotecas externas) voltada para manipulacao de conjuntos finitos, relacoes binarias e classificacao de funcoes. Conta com suporte completo a UTF-8, conversao de nomes de letras gregas, diagrama de Venn em modo texto, importacao de dados e geracao de relatorios em multiplos formatos.

## Recursos principais

- **Entrada de conjuntos (A, B e U):** digitacao direta, preenchimento guiado por regioes do diagrama de Venn ou leitura de arquivos `.txt` e `.csv`.
- **Simbolos gregos:** escrita simplificada por nome (`alfa`, `beta`, `pi`, `\Omega`) com tabela de consulta e conversor interativo.
- **Operacoes:** uniao, interseccao, diferencas (`A - B`, `B - A`), diferenca simetrica, complementar em `U`, inclusao, igualdade, disjuncao, cardinalidades, produto cartesiano `A x B`, conjunto das partes `P(A)` e diagrama de Venn.
- **Relacoes e funcoes:** definicao por pares ordenados ou por expressao matematica `f(x)`; calculo de dominio, imagem e inversa; verificacao de propriedades (reflexiva, irreflexiva, simetrica, antissimetrica, transitiva, equivalencia e ordem parcial) e classificacao (injetora, sobrejetora e bijetora).
- **Ordenacao e busca:** merge sort recursivo estavel (crescente e decrescente) e buscas linear e binaria com contagem de comparacoes.
- **Logs e relatorios:** historico gravado em `registros/execucao.log` e exportacao para `TXT`, `CSV`, `XLSX`, `HTML`, `JSON` e `PDF` em `relatorios/`.

## Como compilar e executar

Requisito: compilador `gcc` (MinGW-w64 ou MSYS2 no Windows, ou GCC padrao no Linux/macOS).

### Windows (PowerShell)

```powershell
.\build.ps1 build     # compila conjuntos.exe
.\build.ps1 test      # compila e executa os testes unitarios
.\build.ps1 run       # compila e executa o programa
.\build.ps1 zip       # gera Analisador-de-Conjuntos.zip
```

Caso o PowerShell bloqueie a execucao de scripts:

```cmd
powershell -ExecutionPolicy Bypass -File .\build.ps1 build
```

### Linux / macOS (ou Windows com Make)

```sh
make          # gera ./conjuntos
make test     # executa os testes
make run      # executa o programa
make clean    # limpa arquivos temporarios
```

## Exemplos de entrada

- **Conjuntos:** `{1, 2, 3, pi}`, `alfa beta gama`, `{}` (vazio). Numeros equivalentes como `1` e `1.0` sao normalizados para o mesmo elemento.
- **Pares ordenados:** `(1,a) (2,b)` ou `{(1,alfa), (2,beta)}`.
- **Expressoes `f(x)`:** `2*x + 1`, `x^2`, `sqrt(x)`, `cos(pi*x)` (sempre use `*` para multiplicacao).
- **Importacao TXT:**
  ```text
  A = {1, 2, 3, pi}
  B = alfa, beta, 3, pi
  ```
- **Importacao CSV:**
  ```csv
  A;B;U
  1;3;1
  2;pi;2
  ```

## Organizacao do repositorio

- `src/` — codigo-fonte dos modulos em C
- `tests/` — bateria de testes unitarios (`test_main.c`)
- `docs/` — documentacao de arquitetura e especificacao
- `Makefile` e `build.ps1` — automacao de build e testes

## Licenca

Distribuido sob a licenca MIT. Consulte o arquivo [LICENSE](LICENSE).
