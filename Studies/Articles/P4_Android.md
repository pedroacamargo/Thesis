# A Survey of Android Application and Malware Hardening (P004)


- Android app is a zip archive with .apk file extension. It generally contains files and folders required for the application.


![[Pasted image 20261225195318.png|267]]

- 

![[Pasted image 20261225195346.png]]


# Android Architecture Overview — guia de estudo

**Ideia central.** O APK é a unidade instalável, o ART executa o código DEX e o Android aplica isolamento entre aplicações ao nível do sistema operativo. Estas três ideias explicam o que a Kouci distribui, onde a sua lógica corre e que garantias a plataforma oferece aos fluxos locais de licença e dados.

## 1. Camadas da plataforma

Lê a Figura 3 do P004 de baixo para cima. A divisão é conceptual. O ART e as bibliotecas nativas dão suporte ao framework e às aplicações.

| Camada | Função | Conceito a reter |
| --- | --- | --- |
| Linux kernel | Gere processos, memória, drivers e controlo de acesso. | O isolamento de aplicações assenta em mecanismos do sistema operativo. |
| Hardware Abstraction Layer (HAL) | Expõe interfaces padronizadas para funcionalidades de hardware implementadas pelo fabricante. | O framework pode oferecer APIs comuns em dispositivos com hardware diferente. |
| Bibliotecas nativas e Android Runtime (ART) | As bibliotecas nativas fornecem capacidades como gráficos e acesso a bases de dados. O ART executa DEX e gere memória com garbage collection. | Numa aplicação podem coexistir código gerido pelo ART e código nativo. |
| Android framework | Oferece APIs para componentes, recursos, permissões e serviços de sistema. | O sistema inicia componentes e gere o seu ciclo de vida. Binder é um mecanismo de comunicação entre processos usado no acesso a serviços do sistema. |
| Aplicações | Usam as APIs do framework e as bibliotecas de que necessitam. | Uma aplicação Android é organizada em componentes e pode ter vários pontos de entrada. |

Leitura: [P004, §2.1 e Figura 3](https://doi.org/10.1016/j.cosrev.2021.100365) · [Android Platform Architecture](https://developer.android.com/guide/platform)

## 2. Componentes e manifesto

- Uma **activity** normalmente apresenta um ecrã ou outro ponto de interação com o utilizador.
- Um **service** executa trabalho sem interface própria e pode expor operações a outros componentes. O Android impõe regras à execução em segundo plano.
- Um **broadcast receiver** recebe eventos publicados pelo sistema ou por aplicações.
- Um **content provider** disponibiliza dados através de uma interface baseada em URIs, sujeita aos controlos de acesso aplicáveis.
- Um **intent** descreve uma ação ou identifica um componente destinatário. A resolução de intents permite ao sistema encaminhar pedidos para componentes.
- O **AndroidManifest.xml** declara componentes, permissões solicitadas e configurações relevantes, incluindo quais dos componentes declarados podem ser expostos a outras aplicações, sujeito a permissões e às regras do Android. O manifesto empacotado resulta da fusão das declarações da app, da variante de build e das bibliotecas.

Leitura: [Application fundamentals](https://developer.android.com/guide/components/fundamentals) · [App manifest overview](https://developer.android.com/guide/topics/manifest/manifest-intro) · [Manage manifest files](https://developer.android.com/studio/build/manage-manifests)

## 3. O que há dentro de um APK

Um APK é um arquivo baseado em ZIP. Um Android App Bundle (AAB) é um formato de publicação a partir do qual se geram APKs. Uma instalação pode usar um APK único ou um APK base acompanhado de APKs divididos (*split APKs*). A tabela descreve entradas típicas, cuja presença depende do pacote.

| Entrada | Conteúdo |
| --- | --- |
| `AndroidManifest.xml` | Manifesto final compilado, normalmente em XML binário. |
| `classes.dex`, `classes2.dex`, … | Bytecode DEX de classes da aplicação e de dependências incluídas na build. |
| `res/` e `resources.arsc` | Ficheiros de recursos e tabela que associa identificadores a valores e ficheiros. |
| `assets/` | Ficheiros lidos pela aplicação através dos respetivos nomes ou caminhos. Podem incluir um bundle React Native. |
| `lib/<ABI>/*.so` | Bibliotecas nativas por ABI, por exemplo `arm64-v8a`. A ABI define convenções binárias para executar e interoperar na plataforma de destino. |
| `META-INF/` | Metadados do pacote. Quando se usa assinatura v1, contém os ficheiros dessa assinatura. Os esquemas v2 e v3 usam um bloco próprio no APK. |

O APK contém o código e os recursos distribuídos. Uma base de dados criada durante a utilização fica no armazenamento da aplicação. Uma base de dados inicial pode, em contrapartida, ser distribuída como um asset.

Leitura: [P004, §2.2](https://doi.org/10.1016/j.cosrev.2021.100365) · [APK Analyzer](https://developer.android.com/studio/debug/apk-analyzer) · [APK Signature Scheme v2](https://source.android.com/docs/security/features/apksigning/v2)

## 4. Da compilação à execução

1. **Java e Kotlin.** Os compiladores produzem bytecode JVM em ficheiros `.class`. O pipeline Android converte esse código e o das dependências geridas em DEX. O D8 é o compilador DEX. Quando a build usa R8, este pode reduzir, otimizar e ofuscar código gerido, consoante a configuração.
2. **DEX e Smali.** DEX é o formato binário de bytecode consumido pelo runtime Android. Smali é uma representação textual das suas instruções, útil para explicar a diferença entre desassemblar DEX e reconstruir uma representação aproximada de alto nível por descompilação.
3. **Dalvik e ART.** O DEX conserva o nome *Dalvik Executable*. Dalvik era o runtime histórico. ART tornou-se o runtime padrão no Android 5.0. Desde o Android 7.0, o ART pode combinar interpretação, compilação durante a execução (JIT) e compilação antecipada (AOT), orientada por perfis conforme a configuração. Evita generalizar a descrição do P004 de compilação na instalação a todas as versões.
4. **Código nativo e JNI.** O código nativo é compilado para uma ABI e distribuído em bibliotecas partilhadas. JNI (*Java Native Interface*) é a interface que permite chamadas entre código gerido e nativo. Uma biblioteca `.so` contém código de máquina para a ABI correspondente.
5. **React Native e Hermes.** O JavaScript segue um pipeline próprio. Quando a build usa Hermes e gera bytecode antecipadamente, esse bytecode é executado pelo Hermes. O ART continua a executar a parte DEX da aplicação. O R8 atua sobre o código gerido Android e não transforma o bundle JavaScript, o bytecode Hermes ou o código de máquina das bibliotecas nativas.

Leitura: [P004, §2.3](https://doi.org/10.1016/j.cosrev.2021.100365) · [D8](https://developer.android.com/tools/d8) · [R8](https://developer.android.com/topic/performance/app-optimization/enable-app-optimization) · [Configure ART](https://source.android.com/docs/core/runtime/configure) · [JNI tips](https://developer.android.com/training/articles/perf-jni) · [Using Hermes](https://reactnative.dev/docs/hermes)

## 5. Fronteiras de segurança relevantes para a tese

| Mecanismo                | Garantia relevante                                                                                                                                                                                                                                                       | Aplicação ao banco de ensaios                                                                                                                                                                                          |
| ------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Sandbox de aplicação** | Por omissão, cada aplicação recebe um UID próprio. Os controlos de acesso do Linux e as políticas SELinux limitam a interação com outras aplicações e o acesso ao armazenamento privado. O isolamento aplica-se também ao código nativo da aplicação.                    | Define a proteção de base dos ficheiros locais perante outras apps. A avaliação deve declarar separadamente as capacidades atribuídas a quem controla o dispositivo ou o processo.                                     |
| **Assinatura do APK**    | O Android verifica a assinatura na instalação e verifica a continuidade da identidade de assinatura nas atualizações, incluindo rotação quando suportada e devidamente autorizada. A assinatura protege a integridade do pacote e estabelece a identidade do signatário. | A verificação do certificado esperado dentro da aplicação é uma medida adicional da variante de integridade. O certificado do APK e a licença de uma funcionalidade paga representam identidades e decisões distintas. |
| **Android Keystore**     | Permite usar chaves sem expor o material da chave ao processo da aplicação. A proteção por hardware depende do dispositivo e da chave efetivamente utilizada.                                                                                                            | A variante cifra os dados locais com uma chave gerida pelo Keystore. A proteção da chave e a disponibilidade dos dados em claro quando a aplicação os processa são propriedades distintas.                             |

O ponto de ligação à dissertação é a execução **offline-first**. Parte da lógica de licença e do processamento dos dados de observação corre no dispositivo, sem depender de uma consulta permanente ao servidor. A assinatura, o isolamento e a proteção de chaves cobrem elementos diferentes deste cenário.

Leitura: [P004, §2.4](https://doi.org/10.1016/j.cosrev.2021.100365) · [Application Sandbox](https://source.android.com/docs/security/app-sandbox) · [App signing](https://developer.android.com/studio/publish/app-signing) · [Android Keystore system](https://developer.android.com/privacy-and-security/keystore)

## 6. Esqueleto da secção em inglês

| Parágrafo | Função | Termos a usar |
| --- | --- | --- |
| 1 | Apresentar as camadas e a relação entre o kernel, o framework e as aplicações. | *Linux kernel*, *hardware abstraction layer*, *application framework* |
| 2 | Partir do APK para explicar o manifesto, os componentes e as representações do código. | *application package*, *manifest*, *DEX bytecode*, *native libraries* |
| 3 | Explicar a execução de DEX no ART e introduzir o runtime JavaScript se estiver presente na build avaliada. | *managed code*, *Android Runtime*, *JNI*, *JavaScript engine* |
| 4 | Explicar as fronteiras de segurança da plataforma e ligá-las à licença e aos dados locais do banco de ensaios. | *application sandbox*, *app signing*, *local licence validation*, *data at rest* |

**Confirma na build avaliada.** Regista o formato de distribuição, os ficheiros DEX, as ABIs incluídas, o motor JavaScript e o formato do bundle, bem como a camada em que correm a decisão de licença e o acesso aos dados. O APK Analyzer serve para inventariar o pacote. A configuração da build e o código do banco de ensaios permitem confirmar a responsabilidade de cada camada.

### Perguntas de revisão

1. Que mecanismos isolam os ficheiros privados de uma aplicação perante outra aplicação?
2. Onde se encontram o código gerido, o código nativo, o manifesto e o bundle JavaScript numa build típica?
3. Qual é a relação entre DEX, Smali e ART? Como entram interpretação, JIT e AOT nessa relação?
4. O que distingue a assinatura do APK, a verificação local do certificado e a avaliação de uma licença?
5. Se o banco de ensaios usar Hermes, que camada executa o bundle e que camada é afetada pelo R8?
6. Porque é que a proteção de uma chave e a proteção dos dados em utilização têm de ser discutidas separadamente?

**Referência de partida.** Sihag, V., Vardhan, M., & Singh, P. (2021). *A survey of android application and malware hardening*. Computer Science Review, 39, 100365. Lê primeiro as secções 2.1–2.4, nas pp. 4–8 do artigo, e usa a documentação oficial acima para os detalhes dependentes da versão e das ferramentas de build. [DOI](https://doi.org/10.1016/j.cosrev.2021.100365)

---

## 2. Problema de Investigação e Objetivo

O ecossistema Android enfrenta uma corrida armamentista contínua entre quem analisa aplicações (antivírus, investigadores, engenheiros inversos) e quem as protege ou esconde (programadores legítimos e autores de malware). O artigo procura responder à questão:

> **Como classificar, comparar e avaliar sistematicamente as técnicas existentes de *hardening* de aplicações e malware Android — incluindo modificações triviais ao APK, ofuscação de código e mecanismos preventivos/evasivos em *runtime* — face à análise estática e dinâmica?**

O artigo diferencia-se de *surveys* anteriores por abranger de forma unificada tanto **ofuscação** como **técnicas preventivas (RASP/evasão)**, para além de comparar estudos de eficácia e ferramentas comerciais/*open-source*.

---

## 3. Fundamentos da Plataforma Android (§2)

Para situar onde cada técnica de *hardening* atua, o artigo revê os pilares do Android:

1. **Arquitetura:** Kernel Linux, HAL, Android Runtime (ART com compilação AOT/JIT via `dex2oat`, substituindo a antiga Dalvik VM), bibliotecas nativas C/C++ (NDK), *Java API Framework* e aplicações de sistema.
2. **Estrutura do APK (arquivo ZIP):**
   * `classes.dex`: bytecode Dalvik (alvo principal da engenharia inversa estática).
   * `lib/`: bibliotecas nativas compiladas (`.so`).
   * `META-INF/`: metadados de assinatura e integridade (`CERT.RSA`, `CERT.SF`, `MANIFEST.MF`).
   * `AndroidManifest.xml`, `res/`, `assets/` e `resources.arsc`.
3. **Modelo de Segurança Nativo:**
   * Segurança Linux (DAC + MAC/SELinux) e *sandboxing* por UID.
   * **Assinatura digital:** garante integridade e autoria do pacote; aplicações modificadas exigem nova assinatura com outra chave.
   * Cifra de armazenamento (*File-Based Encryption* / *Full-Disk Encryption*), ICC (*Intents*) e modelo de permissões (*Normal*, *Dangerous*, *Signature*, *SignatureOrSystem*).

---

## 4. Taxonomia de Técnicas de *Hardening* (§3, Fig. 8)

O contributo central do artigo é a organização das técnicas em **quatro grandes categorias**:

### 4.1. Técnicas Triviais de APK (§3.1)
Transformações de baixo custo técnico que não exigem alteração complexa da lógica, mas alteram a assinatura (*hash*) do ficheiro para evadir deteção básica:
* **Repackaging:** descompactar o APK, alterar/injetar código (*baksmali*/*smali*), reempacotar e voltar a assinar com chave própria.
* **Disassembling and Reassembling:** desmontar e remontar `classes.dex` com `apktool`, reordenando bytecode.
* **Realignment:** uso de `zipalign` para alterar alinhamento de 4 bytes.
* **Manifest File Modification:** renomeação de pacotes, atividades e serviços no `AndroidManifest.xml`.

### 4.2. Ofuscação de Código (§3.2)
Transformações que preservam a semântica da aplicação, mas dificultam a leitura e a análise estática/dinâmica:

| Subcategoria | Técnicas Principais |
| :--- | :--- |
| **Constant Data Obfuscation** | *Literal encoding* (funções inversíveis ou expressões opacas), *Mixed Boolean-Arithmetic* (MBA), *White-Box Cryptography* (esconder chaves na lógica da cifra). |
| **Variable Data Obfuscation** | *Variable splitting/merging*, **Identifier renaming** (classes, métodos, campos — ex.: ProGuard/R8), *Data reordering*, *Array restructuring* (*splitting/merging/folding/flattening*), *Data Space Randomization* (DSR). |
| **Code Logic Obfuscation** | *Opaque predicates*, *Code reordering*, *Instruction substitution*, *Dead/junk code insertion*, *Function call addition/removal* (*inlining/outlining*), *Loop transformations*, *Call indirections* (métodos *proxy*), *Program encoding* (**cifra de strings e classes**), *Self-modifying code*, *Control Flow Flattening* (CFF), *API hiding*, *Java reflection*, *Native code obfuscation* (NDK + OLLVM) e *Library hiding*. |

### 4.3. Técnicas Preventivas / RASP (§3.3)
Mecanismos ativos que detetam e reagem a ambientes hostis ou ferramentas de análise:
* **Anti-tampering (Integrity Checking):** verificação da assinatura/digest do APK no arranque ou através de *checkers* distribuídos pelo código.
* **Anti-hooking:** deteção de *frameworks* de instrumentação em memória/sistema (Frida, Xposed, Cydia Substrate).
* **Anti-debugging:** deteção de depuradores nativos ou JDWP (`FLAG_DEBUGGABLE`, desvios de tempo, sinais).
* **Anti-emulation:** heurísticas estáticas (propriedades de `Build`, IMEI, ficheiros) e dinâmicas (sensores, FPS, CPU).
* **Device binding:** associação da app a identificadores únicos do dispositivo.
* **Anti-rooting:** procura de binários (`su`, `busybox`), pacotes de gestão de *root* (Magisk, SuperSU, RootCloak) e diretórios.
* **Anti-tainting, Anti-keylogger e Anti-screen reader** (`FLAG_SECURE`).

### 4.4. Outras Técnicas (§3.4)
* **Network Communication Hardening:** HTTPS/TLS, DNS-over-TLS, *certificate/public-key pinning*, validação de entradas e cifra ponta a ponta.
* **Resource-Centric Obfuscation:** renomeação de recursos, cifra de ficheiros em `res/` e `assets/`, e esteganografia (*code/package hiding*).

---

## 5. Eficácia e Ferramentas (§4–§5, Tabelas 4 e 5)

* **Comparação de Eficácia (Tabela 4):**
  * A **cifra de recursos, *strings* e classes** é classificada com a maior força de ofuscação/evasão contra análise estática, mas acarreta também maior sobrecarga de tamanho (*size overhead*).
  * Técnicas simples (*repackaging*, *reassembly*, inserção de código morto isolada) oferecem resistência baixa e são facilmente contornadas por análise avançada ou *code shrinking* do próprio Android.
  * A **combinação de técnicas** aumenta substancialmente a complexidade para o analista, mas agrava o custo de espaço e manutenção.
* **Panorama de Ferramentas (Tabela 5):**
  * Compara ferramentas comerciais e *open-source* (como **ProGuard**, **DexGuard**, **DashO**, **DexProtector**, **Promon Shield**, **Allatori**, **Bangcle**, **Arxan**, **SecNeo**) segundo cobertura de funcionalidades (CO, AD, AE, AH, AR, AT, RP, DB, AK, AS, SN).

---

## 6. Limitações e Lacunas Identificadas (§7)

### Limitações do Estudo
* **Desfasamento temporal:** publicado em 2021 (fecho em 2020), anterior às otimizações mais recentes do **R8** e a APIs modernas do Android.
* **Avaliação qualitativa heterogénea:** a Tabela 4 agrega resultados de estudos prévios com metodologias diferentes, sem um banco de ensaios unificado nem medição de tempos de ataque.
* **Enfoque em malware:** grande parte da discussão centra-se em evasão de scanners antivírus por malware, e não na proteção legítima de aplicações *offline-first*.
* **Ausência de Android Keystore:** não avalia proteção de chaves não exportáveis apoiadas por hardware vs. software nem a exposição de dados decifrados em memória durante o uso.

### Desafios em Aberto (Apontados pelos Autores)
1. Falta de *benchmarks* e metodologias padronizadas para avaliar eficácia e eficiência de transformações de ofuscação.
2. Necessidade de determinar combinações ótimas que equilibrem resistência e sobrecarga de espaço/complexidade.
3. Escassez de análises formais e modelos de teoria dos jogos para endurecimento vs. deteção.
4. Evolução esperada de ofuscação em *runtime* (reflexão e código nativo) e ataques de canal lateral em Android.

---

## 7. Relevância Direta para a Dissertação (*Kouci*)

| Elemento do P004 | Ligação ao Trabalho do Kouci |
| :--- | :--- |
| **Taxonomia de *hardening* (Fig. 8)** | Enquadra rigorosamente as três proteções do banco de ensaios: **R8** (*identifier renaming* / otimização), **verificação local do certificado** (*anti-tampering*) e cifra de dados (*constant/resource protection* complementada pelo Keystore). |
| **Fundamentos Android (§2)** | Sustenta a secção de *Background* (ART/DEX, estrutura do APK e mecanismo de assinatura digital). |
| **Lacuna de avaliação (§7)** | Valida diretamente a pertinência metodológica da tese: em vez de apenas classificar técnicas qualitativamente, o estudo mede **esforço observado de ataque** e **custo do defensor** (tempo de integração, tamanho do APK, arranque e acesso a dados) num cenário *offline-first* controlado. |
| **Referência derivada (`B003`)** | Aponta para Haupert et al. (2018), *Honey, I Shrunk Your App Security: The State of Android App Hardening*, útil para perceber como apps legítimas usam *hardening*. |

---

## 8. Mapa de Evidências (Páginas-Chave no PDF)

* **pp. 4–8 (§2):** Arquitetura Android, estrutura do APK e *security framework*.
* **p. 9 (Fig. 8):** Taxonomia hierárquica completa das técnicas de *hardening*.
* **pp. 9–17 (§3):** Descrição detalhada das técnicas triviais, ofuscação e preventivas.
* **pp. 17–18 (§4):** Evolução temporal (Fig. 14) e eficácia comparativa.
* **p. 19 (Tabelas 4 e 5):** Matriz de força vs. *size overhead* e comparação de ferramentas.
* **pp. 19–20 (§7):** Discussão, limitações e direções de investigação futura.