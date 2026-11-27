.data
    vetor:
        .align 2
        .space 20 #4 elementos + 1 espaco por seguranca

.text
    main:
        la $a0, vetor      # Carrega o endereço do vetor em $a0
        li $a1, 0          # esq = 0
        li $t0, 0          # t0 indica o índice atual do vetor
        li $t1, 20         # t1 eh o tamanho do vetor
        addi $a2, $t1, -1  # dir = tam - 1
        li $a3, 0          # a3 = meio do vetor

        li $t2, 4          #t2 vai ser usado pra preencher o vetor de 4 a 1

    jal preencheVetor

    # { 4, 3, 2, 1}
    preencheVetor:
      beq $t0, $t1, vetorCheio   #quando indice = TAM, terminou de preencher
      sw $t2, vetor($t0)          #vetor no indice t0 recebe t2 atual 
      addi $t0, $t0, 4            #indice vai pro proximo elemento
      addi $t2, $t2, -1          #valor diminui uma unidade
      j preencheVetor
    vetorCheio: jr $ra

    jal merge_sort

    merge_sort:
        # SALVAR NA PILHA***********
        slt $t3, $a1, $a2    # Se a1 < a2, t3 = 1, senão, t3 = 0;
        beq $t3, $zero, exit

        #calcular o meio (t4)
        sub $t4, $a2, $a1    # t4 = dir - esq 
        add $t4, $a1, $t4    # t4 = esq + (dir - esq)
        srl $t4, $t4, 2      # t4 / 2
        move $a3, $t4        # ver se eh melhor calcular direto no a3?

        # Aqui vai ter que tomar cuidado com a pilha, já que vai ter chamada recursiva.
        # parametros : vetor, esq, meio
        jal merge_sort

        # volta aqui depois
        # parametros : vetor, meio, direita
        jal merge_sort

        # volta aqui depois
        # parametros : v, esq, meio, direita
        jal merge


    exit: jr $ra