The development of code obfuscation techniques is driven by the desire to hide the
specific implementation of a program from automatic or human-assisted analysis of
executable code.

**Can modern software obfuscation techniques continue to provide meaningful protection against increasingly sophisticated code analysis techniques?**

Why software obfuscation exists:

| Application         | Objective                                                                                       |
| ------------------- | ----------------------------------------------------------------------------------------------- |
| Malware             | Conceal malicious functionality and interfere with analysis                                     |
| Commercial software | Protect intellectual property, algorithms, licensing mechanisms and proprietary implementations |

**Connection to Kouci:** Your application contains licensing decisions and data-processing logic that must operate locally. An attacker may only be interested in a small part of the application rather than its entire architecture.

The main goal of this survey is thus to provide a comprehensive picture of the state of the art in code obfuscation and of its effectiveness against deobfuscation techniques and code analysis tools that are available today.

## 1.1 Software Diversity

**Software diversity** consists of distributing different representations of the same program while preserving its functionality. This is related do **Kouci**, since the application has different versions and models to different clubs.

All versions behave identically, but their internal representations differ, the objective is to reduce the transferability of analysis or attacks developed against one particular instance.

```
		 Original Program
				|
  +-------------+-------------+
  |             |             |
Version A     Version B     Version C
  |             |             |
User A        User B        User C
```

## 1.2 The theoretical limitations of obfuscation

### 1.2.1 Virtual Black-box Obfuscation

In 2001, Barak et al. demonstrated the impossibility of constructing a general-purpose obfuscator satisfying a particular strong cryptographic security definition known as **Virtual Black-Box Obfuscation (VBB)** for arbitrary programs.

**Virtual Black-box Obfuscation**: The ideal objective is that possessing the obfuscated implementation should reveal no more useful information than interacting with the original program as a black box. The analyst can observe inputs and outputs, but should learn nothing additional from inspecting the protected implementation.

The impossibility result concerns achieving this strong guarantee universally. It does **not** mean that every form of obfuscation is useless or that protecting particular classes of programs is impossible.

### 1.2.2 Indistinguishability Obfuscation (iO)

The paper also discusses a different cryptographic notion called indistinguishability obfuscation.

Simplifying its definition, if two equivalent circuits have the same size, their obfuscated representations should be computationally indistinguishable.

This differs from VBB because it does not necessarily guarantee that the analyst learns nothing beyond input-output behavior.

The paper mentions the 2013 construction proposed by Garg et al., but questions the practical applicability of such theoretical developments to commercial software protection.

**Practical software obfuscation is primarily a mechanism for increasing analysis difficulty and cost, rather than providing an absolute security guarantee.**

## 1.3 Analysis Scenarios Framework

Obfuscation cannot be evaluated meaningfully without first defining:
1. What the analyst wants to achieve.
2. How the analyst attempts to achieve it.

| Analysis category          | Executes program?    | Reasons about semantics?     | Human involvement |
| -------------------------- | -------------------- | ---------------------------- | ----------------- |
| Pattern Matching           | No, in its pure form | No                           | Usually minimal   |
| Automated Static Analysis  | No                   | Yes                          | Usually minimal   |
| Automated Dynamic Analysis | Yes                  | Yes, for observed executions | Usually minimal   |
| Human-Assisted Analysis    | Possibly             | Yes                          | High              |

### 1.3.1 Pattern Matching

Pattern matching is a syntactic form of analysis.

It searches for known patterns in a binary or bytecode representation without necessarily understanding what those patterns mean.

Examples include searching for:

- Byte sequences.
- Strings.
- Instruction patterns.
- Regular expressions.
- Known function signatures.
- Statistical characteristics.

Pattern matching is generally fast and scalable but has limited ability to understand unfamiliar code.

### 1.3.2 Automated Static Analysis

Static analysis examines a program without executing it.

Unlike pure pattern matching, it attempts to reason about program semantics.

It can reconstruct information such as:

- Control-flow graphs.
- Potential execution paths.
- Function relationships.
- Variable dependencies.
- Possible values.
- Program structure.

A decompiler that reconstructs conditions and branches from bytecode performs static analysis.

**Relevant Android tools:** JADX, Apktool and Ghidra, depending on how they are used.

### 1.3.3 Automated Dynamic Analysis

Dynamic analysis examines a program during execution or through previously recorded execution traces.

Instead of asking what the program could theoretically do, dynamic analysis observes what it actually does under specific conditions.

It can observe:

- Runtime values.
- Function calls.
- Memory accesses.
- Execution traces.
- System interactions.
- Data propagation.

Its principal limitation is that it only observes the execution paths that are explored.

**Relevant Android tools:** Frida, debuggers and runtime instrumentation frameworks.

### 1.3.4 Human-Assisted Analysis

The paper considers this the most capable category.

A human analyst can use multiple tools, interpret evidence, formulate hypotheses and adapt their approach when a particular technique fails.

For example, the analyst may begin with static analysis and subsequently use dynamic analysis to verify their interpretation.

The strength of this category comes from the human's ability to reason and adapt.

Its disadvantages include cost, time requirements and difficulty of scaling.


### 1.4 Four objectives of an analyst

Objective 1 — Locating Data (LD): The analyst wants to discover particular information embedded in the program, does not necessarily need to understand the entire program to recover the desired information.

Objective 2 — Locating Code (LC): The analyst wants to identify where a particular functionality is implemented, the goal is to locate the relevant implementation, not necessarily to understand it completely.

Objective 3 — Extracting Code (EC): The analyst wants to isolate a functionality together with the dependencies necessary to execute or reuse it. The paper also discusses **in-situ reuse**, where an existing component is used in its original execution environment without necessarily being extracted into an independent program.

Objective 4 — Understanding Code (UC): The analyst wants to understand the structure, semantics and behavior of a program or a nontrivial fragment of it. This is the most ambitious objective.

|Analyst objective|Pattern matching|Static analysis|Dynamic analysis|Human-assisted|
|---|:-:|:-:|:-:|:-:|
|Locating data|✓|✓|✓|✓|
|Locating code|✓|✓|✓|✓|
|Extracting code|—|✓|✓|✓|
|Understanding code|—|✓|✓|✓|

**Identifying, understanding, extracting and modifying functionality are different achievements.**

This distinction will be particularly important when evaluating LLMs.

![[Pasted image 20261221161605.png]]


## 2. Software Obfuscation

> [!NOTE] Check this out
> **Converting static data to procedures**: All published whitebox algorithms have been broken so far

```
Software Obfuscation
│
├── 1. Data Obfuscation
│   ├── Reordering data
│   ├── Encoding
│   └── Converting static data to procedures
│
├── 2. Static Code Rewriting
│   ├── Instruction replacement
│   ├── Opaque predicates
│   ├── Dead code
│   ├── Irrelevant code
│   ├── Reordering
│   ├── Loop transformations
│   ├── Function splitting/recombination
│   ├── Aliasing
│   ├── Name scrambling
│   ├── Control-flow obfuscation
│   ├── Parallelized code
│   ├── Removing library calls
│   └── Breaking relations
│
└── 3. Dynamic Code Rewriting
    ├── Packing/encryption
    ├── Dynamic code modification
    ├── Environmental requirements
    ├── Hardware-assisted obfuscation
    ├── Virtualization
    └── Anti-debugging/anti-disassembly
```

### 2.1 Reordering of data

|Technique|Explanation|
|---|---|
|Variable splitting|Represent one logical variable using multiple physical variables|
|Variable merging|Combine multiple logical variables into one representation|
|Array splitting|Divide an array into multiple arrays|
|Array merging|Combine multiple arrays|
|Array folding|Increase the number of array dimensions|
|Array flattening|Reduce the number of array dimensions|
|Data reordering|Change the physical organization of logically related information|

#### 2.1.1 Variable splitting

```
Original representation:
	Variable V
        
Transformed representation:
	Part A + Part B
		   ↓
	Logical value V
```

**Locality**: tendency for logically related data to be physically close together within a representation, an analyst may infer relationships between values partly from their proximity. Reordering data reduces this structural clue.

**Limitation**:  Data reordering does not necessarily change the information required by the program. The underlying relationships can potentially be recovered through data-flow analysis or runtime observation.

#### 2.1.2 Encoding

Encoding converts data into an alternative representation, this can prevent information from appearing directly in its original form in the executable.
However, encoding should not automatically be confused with cryptographic encryption.
Encoding may interfere with simple analysis, but the existence of a decoding mechanism can provide useful information to an analyst.

#### 2.1.3. Converting Static Data to Procedures

Instead of storing information explicitly, an application can compute it when required.

```
Traditional representation:
	Stored constant → Used by application

Procedural representation:
	Computation → Generated value → Used by application
```

The original value does not necessarily exist explicitly in the distributed binary. Nevertheless, **if the application needs the original value during execution, it may become observable.**

**White-box cryptography**

The paper describes white-box cryptography as an extreme example of integrating sensitive information with program computation.
Traditional cryptography commonly assumes that cryptographic keys remain secret.
White-box cryptography investigates scenarios in which an adversary may possess extensive access to the implementation and its execution environment.

```
Traditional cryptographic model:
	Algorithm + Secret Key → Cryptographic Operation

White-box cryptographic model:
	Key-dependent implementation → Cryptographic Operation
```

Its objective is to make recovering the underlying key difficult even when the implementation itself is accessible.

### 2.2 Static Code Rewriting

**Metamorphism**: refers to automated transformations that generate syntactically different representations of executable code while retaining its functionality.

#### 2.2.1. Replacing Instructions

```
Representation A ──┐
                   ├── Equivalent observable behavior
Representation B ──┘
```

The paper also discusses instruction-frequency normalization and the importance of considering instruction side effects.

For example, instructions that appear to produce equivalent results may differ in their effects on processor flags or other machine state.


**An apparently equivalent transformation is not necessarily semantically equivalent in every execution context.**


#### 2.2.2. Opaque Predicates

An **opaque predicate** is a Boolean-valued expression whose relevant outcome is known to the obfuscator but difficult for a particular analyzer to determine, the predicate may introduce apparent complexity into a program's control flow without changing its intended behavior.

|Type|Definition|
|---|---|
|Traditional opaque predicate|The obfuscator knows the relevant result, which is difficult for the analyzer to establish|
|Dynamic opaque predicates|Related predicates have correlated outcomes within a particular execution, although those outcomes may differ between executions|
|Temporally unstable opaque predicates|Evaluations at different points during execution can produce different results|

More sophisticated analysis can sometimes resolve these predicates, so their effectiveness is dependent on the analyzer.

#### 3.2.3. Dead Code

Dead code is code that is never executed, it can appear to be part of the program's control flow even though it is unreachable under the relevant execution conditions. The additional code may increase the amount of information an analyst must examine.


#### 2.2.4. Irrelevant Code

Irrelevant code, also referred to as garbage code, consists of operations that can execute but do not affect the program's relevant behavior.

|Dead code|Irrelevant code|
|---|---|
|Does not execute|Can execute|
|Unreachable in the relevant execution model|Reachable|
|Does not contribute to functionality|Does not contribute to functionality|
|Can complicate static analysis|Can complicate both the representation and execution trace|
A NOP instruction is a simple example of an operation that does not change ordinary computational state, although timing and other low-level effects can matter depending on the observation model.
#### 2.2.5. Reordering

Instructions, statements or expressions may be reorganized when their order is not essential to the program's behavior, the major idea is that the physical organization of a program is not necessarily a direct representation of its logical functionality. The paper also discusses how functionality may be distributed across different modules.

#### 2.2.6. Loop Transformations

The central concept is that **equivalent computational behavior does not imply identical control-flow structure**.

|Technique|Explanation|
|---|---|
|Loop tiling|Divide an iteration space into smaller blocks|
|Loop unrolling|Replicate the loop body to reduce loop-control iterations|
|Loop fission|Divide one loop into multiple loops containing portions of the original work|

#### 2.2.7. Function Splitting and Recombination

Functions are important abstractions for human understanding, a program's logical functionality does not always have to correspond neatly to separate functions in its compiled representation.

|Technique|Explanation|
|---|---|
|Function cloning|Introduce structurally different but semantically equivalent execution paths|
|Function merging|Combine the implementation of multiple functions|
|Function splitting|Divide a functionality among different functions|
|Overlapping functions|Share parts of a binary representation between functions|
|Code interleaving|Interweave independent pieces of program functionality|

For an analyzer interested in extracting a function, discovering the relevant dependencies becomes particularly important.

#### 2.2.8. Aliasing

**Aliasing occurs when multiple references point to the same memory location.**

```
Reference A ─────┐
                 ├── Memory location X
Reference B ─────┘
```

A modification through reference A may also affect the value observed through reference B, this introduces challenges for static analysis because the analyzer must establish which references may refer to the same object.

**Alias analysis** attempts to determine whether different expressions or pointers may reference the same memory location.

|Concept|Question|
|---|---|
|May-alias|Could these references refer to the same location?|
|Must-alias|Are these references guaranteed to refer to the same location?|

Determining pointer relationships precisely in general programs is computationally challenging.

The paper discusses how additional alias relationships can increase analysis complexity, but also observes that theoretically difficult problems do not always translate into strong practical obfuscation.

#### 2.2.9. Name Scrambling -> Important to R8

**Name scrambling** removes meaningful semantic information from identifiers.

For example:

```Java
calculateTotalScore()
```

may become:

```Java
a()
```

The program's behavior can remain unchanged while the identifier provides substantially less information.

This is especially relevant to representations that preserve class, method and field names, such as Java bytecode.

Native compiled binaries often contain fewer original source-level identifiers, especially when symbol information has been removed.

##### Why this matters for R8

This is one of the most directly relevant techniques for your dissertation.

Identifier renaming can remove useful semantic clues from compiled Android code.

However:
- Losing a meaningful name does not necessarily hide the function's behavior.
- An analyst may infer functionality from surrounding operations.
- A meaningful replacement name may be recovered without recovering the exact original identifier.

The last distinction is particularly important for AI-based analysis.

An LLM might correctly infer that a function validates a license without knowing that its original source-code name was `validateSubscription()`.

**Semantic recovery and exact identifier recovery are different objectives.**

The paper itself predates modern LLMs; this is a research implication for your work.


#### 2.2.10. Control-Flow Obfuscation

##### Basic block

A basic block is a sequence of instructions with a single entry point and no internal branching, apart from a possible control transfer at its end.

##### Control-flow graph (CFG)

A CFG represents the possible transitions between basic blocks.

```
	  Start
		|
	Condition
	 /     \
	/       \
Block A    Block B
	\       /
	 \     /
	  End
```

Each node represents a basic block, and each edge represents a potential control transfer.

Control-flow analysis helps reconstruct conditions, loops, branches and other program structures.
##### Control-flow flattening

Control-flow flattening is a transformation that changes the organization of control flow so the original relationships between basic blocks are less apparent.

The paper discusses dispatcher-based representations as a prominent example.

The transformed CFG may be substantially different from the original despite maintaining equivalent behavior.

The paper also describes other approaches for obscuring control transfers, including indirect control-flow representations.

##### Why this is relevant

Control-flow transformations can affect:

- Automated CFG reconstruction.
- Decompilation.
- Static program understanding.
- Dependency analysis.
- Function extraction.

However, a more complicated graph does not automatically establish stronger protection. Its effectiveness must be evaluated against the particular analysis technique.

#### 2.2.11. Parallelized Code

Parallelized code introduces multiple concurrent execution flows.

Originally developed largely for performance optimization, parallelization can also make code comprehension more difficult.

An analyzer may need to reason about:
- Multiple threads.
- Scheduling.
- Shared state.
- Synchronization.
- Dependencies between concurrent operations.

The presence of multiple possible execution orders can complicate reasoning about program behavior.

Nevertheless, observed complexity depends on the actual dependencies and concurrency introduced.

#### 2.2.12. Removing Standard Library Calls

Standard library calls often reveal information about program functionality.

For example, encountering a call to a well-known mathematical function can immediately help an analyst infer what a larger computation does.

The paper discusses the removal or alteration of recognizable library abstractions as a way of reducing these semantic clues.

The essential observation is that analysts benefit from recognizable interfaces and previously understood components.

This also explains the usefulness of library-recognition tools in reverse engineering.

#### 2.2.13. Breaking Relations

Object-oriented software contains structural relationships that provide useful information to an analyst.

Examples include:

- Class hierarchies.
- Inheritance.
- Method relationships.
- Object types.
- Function calls.
- Module boundaries.

The paper describes transformations that change these relationships.

|Technique|Explanation|
|---|---|
|Class splitting|Distribute a class's functionality across multiple classes|
|Class coalescing|Combine classes|
|False refactoring|Introduce relationships that do not reflect the original logical organization|
|Object type hiding|Reduce the visibility of meaningful object-type information|
|Class hierarchy flattening|Remove or restructure inheritance relationships|
These transformations target the analyst's ability to infer design intent from the program's structure.

This is relevant to Java-based software because bytecode may preserve substantial information about classes, methods and their relationships.

### 2.3. Dynamic Code Rewriting

