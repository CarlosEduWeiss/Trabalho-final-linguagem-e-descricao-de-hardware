# Grêmio Invaders

Trabalho de Linguagem e Descrição de Hardware. O jogo em Assembly roda na placa Altera DE0, com controles nos botões da placa e imagem na saída VGA.

## Arquitetura

O MIPS_S é um soft processor multiciclo descrito em VHDL. O módulo principal, em rtl/de0_gremio_invaders.vhd, conecta a CPU à ROM de instruções, à RAM de dados e aos periféricos. Ao sair do reset, a CPU busca a instrução j main na ROM. O salto atualiza o PC para a rotina principal.

Durante a partida, a CPU lê o estado dos controles no endereço 0xFFFF0004. O programa atualiza a posição da nave na RAM e escreve os pixels do sprite na região de vídeo, que começa em 0xFFFF0008. O jogo desenha em um buffer e solicita que o circuito copie o quadro para o buffer de exibição. O VGA lê esse buffer e gera os sinais para o monitor.

## Execução na DE0

1. Abra de0_gremio_invaders.qpf no Quartus compatível com a DE0.
2. Para gerar o bitstream, compile o projeto. O arquivo output_files/de0_gremio_invaders.sof também acompanha esta entrega.
3. Conecte a DE0 ao computador pelo USB-Blaster e ligue a saída VGA ao monitor.
4. No Programmer do Quartus, selecione USB-Blaster e carregue o .sof com Program/Configure.
5. Use BUTTON1 para iniciar e atirar. Use BUTTON2 para mover à esquerda e BUTTON0 para mover à direita.

## Alteração do jogo

1. Faça as alterações na pasta asm. Por exemplo, edite sprites.asm para mudar as cores de um sprite.
2. Monte asm/space_invaders.asm no MARS e exporte os segmentos .text e .data em formato hexadecimal para mars_dumps/prog.txt e mars_dumps/data.txt.
3. Na raiz do projeto, execute:

    python tools/mars2init.py mars_dumps/prog.txt mars_dumps/data.txt --prog-bits 11 --data-bits 11 -o rtl

4. Recompile no Quartus e grave o novo .sof na DE0.

## Validação e créditos

O jogo foi testado na DE0. A pasta sim contém bancadas de teste em VHDL e dados de apoio para a CPU.

A adaptação usa como base o [Space Invaders em Assembly MIPS](https://github.com/varughese/space-invaders-asm), de Mathew Varughese. O desenvolvimento da adaptação contou com auxílio de IA.
