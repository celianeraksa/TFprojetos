.data
    vetor:
        .align 2
        .space 20 #4 elementos + 1 espaco por seguranca

.text
    main:
        #alteracoes de tamanho em bytes -> indice (ver se fica mais facil)
        la $a0, vetor             # $a0 = endereço base do vetor
        li $a1, 0                 # $a1 = esq = 0

        li $t0, 0                 # t0 indica o índice atual do vetor (bytes)
        li $t2, 4                 #t2 vai ser usado pra preencher o vetor de 4 a 1
        
        li $t1, 5                 # t1 eh o tamanho do vetor (bytes)
        addi $a2, $t1, -1         # dir = tam - 1

        jal preencheVetor
        jal merge_sort

        # Encerrar o programa
        li $v0, 10                # código 10 encerra a execução
        syscall                   # chama o sistema para finalizar


    # --------------------------- FUNÇÕES -------------------------------------
    # { 4, 3, 2, 1}
    preencheVetor:
      beq $t0, $t1, vetorCheio    #quando indice = TAM, terminou de preencher
      sw $t2, vetor($t0)          #vetor no indice t0 recebe t2 atual 
      addi $t0, $t0, 4            #indice vai pro proximo elemento
      addi $t2, $t2, -1           #valor diminui uma unidade
      j preencheVetor
    vetorCheio: jr $ra


    merge_sort:
        # Salva $ra, $a0, $a1, $a2 e $s0 na pilha
        addi $sp, $sp, -20
        sw $ra, 16($sp)   
        sw $a0, 12($sp)       
        sw $a1, 8($sp)
        sw $a2, 4($sp)
        sw $s0, 0($sp)

        slt $t3, $a1, $a2                   # Se a1 < a2, t3 = 1, senão, t3 = 0;
        beq $t3, $zero, fim_merge_sort      # se a1 >= a2, pula para o fim

        #calcular o meio (s0) -> esq + (dir - esq) / 2 (evita overflow em vetores grandes)
        sub $s0, $a2, $a1         # s0 = dir - esq
        srl $s0, $t4, 1           # s0 / 2 
        add $s0, $a1, $t4         # s0 = esq + (dir - esq)/2

        # Aqui vai ter que tomar cuidado com a pilha, já que vai ter chamada recursiva.
        # parametros : vetor, esq, meio
        jal merge_sort

        # volta aqui depois
        # parametros : vetor, meio, direita
        # copia meio em a1
        jal merge_sort

        # volta aqui depois
        # parametros : v, esq, meio, direita
        # copia meio em a2
        jal merge


    exit: jr $ra
    
    merge:
