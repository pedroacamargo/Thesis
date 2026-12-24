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

The defining characteristic of dynamic code rewriting is that the representation of **code visible during static inspection differs from the code executed at runtime**.

#### 2.3.1. Packing and Encryption

**Packing** represents executable code in a compressed, encoded or encrypted form that must be reconstructed before execution.

**Polymorphism versus metamorphism**

|Property|Polymorphism|Metamorphism|
|---|---|---|
|Main idea|Produce varying external code representations|Transform the executable code itself|
|Typical emphasis|Different encoded representations or decoding components|Semantically equivalent rewritten instructions|
|Observable functionality|Preserved|Preserved|

#### 2.3.2. Dynamic Code Modification

Dynamic code modification refers to changes to executable code during runtime.

This creates challenges for analysis tools that assume executable code remains unchanged.

The conceptual distinction is between the program's initial representation and the sequence of instructions actually executed.

**Self-modifying code**
Self-modifying code is executable code that changes its own instruction representation during operation.

It can be difficult to model statically because the future instructions depend on runtime state.

However, execution traces may reveal the behavior of the modified code.

#### 2.3.3. Environmental Requirements

An application may only be able to access or execute particular functionality when an external requirement is satisfied.

This is described through the concept of an **activation environment**.

From the perspective of program analysis, a missing external prerequisite can make behavior inaccessible within the analyzed environment.

The paper's main point is that protection may become dependent on information or resources that are not contained within the distributed executable.

The strength of such mechanisms depends on whether the analyst can obtain or reproduce the required environment.

#### 2.3.4. Hardware-Assisted Code Obfuscation -> Android Keystore

A software-only protection generally operates within an environment the analyst may control.

Hardware-assisted protection can potentially introduce a trust boundary outside the ordinary application process.

The paper discusses Intel SGX as an example of a hardware-based isolation mechanism, in the context of research available at the time.

**Connection to dissertation**
This is particularly useful when studying Android Keystore, Trusted Execution Environments and StrongBox.

The important question is not simply whether hardware exists, but:

**Which operations and information remain protected by the hardware boundary, and which remain accessible to the application process?**

#### 2.3.5. Virtualization

Software-protection virtualization converts program functionality into a representation interpreted by a virtual machine.

This involves a different abstraction from ordinary native instruction execution.

```
Original functionality
          ↓
Virtual instruction representation
          ↓
Virtual machine interpreter
          ↓
Program behavior
```

An analyst may need to understand the virtual machine's semantics before understanding the functionality represented by its virtual instructions.

The paper also discusses table-based and finite-state-machine-based interpretation.

**Distinction from Android ART**
Android's ordinary runtime architecture should not automatically be described as security-oriented virtualization obfuscation.

Using a bytecode runtime and deliberately virtualizing program functionality to increase analysis difficulty are different concepts.

**Domain flattening**
The paper later introduces an important analysis challenge associated with virtualization: **domain flattening**.

Information from different locations in the original program may appear at the same interpreter locations during static analysis.

Consequently, a static analyzer may merge information that originally belonged to separate computational states, reducing precision.

More sophisticated analysis may distinguish virtual instruction locations and recover some of the lost precision.

#### 2.3.6. Anti-Debugging and Anti-Disassembly

These categories aim to interfere with the tools used to analyze a program.

| Technique        | Target                                               |
| ---------------- | ---------------------------------------------------- |
| Anti-debugging   | Runtime debugging and related observation mechanisms |
| Anti-disassembly | Reconstruction of executable instructions            |

The paper discusses the existence of mechanisms that interfere with assumptions made by debuggers and disassemblers.

Their effectiveness depends on the tools used by the analyst and whether alternative analysis methods remain available.

For your dissertation, understand these as categories of software resilience. They are outside your mandatory experimental scope.


## 3. Code Analysis

### 3.1. Pattern Matching

Pattern matching is concerned with recognizing known structures.

It does not necessarily attempt to understand program semantics.

The paper identifies several forms:

| Technique                       | Information examined                              |
| ------------------------------- | ------------------------------------------------- |
| Byte matching                   | Specific byte sequences                           |
| String matching                 | Textual information                               |
| Regular expressions             | Flexible syntactic patterns                       |
| Instruction matching            | Sequences of instructions                         |
| Statistical classification      | Statistical characteristics of the representation |
| Machine learning classification | Learned patterns in program representations       |

The authors classify machine learning approaches that essentially treat a program as a sequence of bytes as pattern matching.

This is not equivalent to claiming that all machine learning or modern LLM-based analysis belongs to that category.

**FLIRT**
The paper discusses **Fast Library Identification and Recognition Technology (FLIRT)**, available in IDA.

Its purpose is to recognize known library functions by comparing their representations against previously generated signatures.

Conceptually:

```
Unknown compiled function
            ↓
Comparison with known signatures
            ↓
Recognized library function
            ↓
Additional semantic information for analyst
```

Instead of analyzing a known function from scratch, the reverse engineer can benefit from its recognized identity.

**Differential pattern matching**
Differential approaches compare multiple representations or artifacts.

Examples include:
- Comparing two control-flow graphs.
- Comparing instruction traces.
- Comparing different versions of a program.

The paper classifies these approaches according to their initial analysis stage when they depend on static or dynamic analysis.

**Fundamental limitation**
Pattern matching depends on recognizable characteristics.

A change in representation can invalidate a previously established pattern even when the underlying behavior remains unchanged.

More sophisticated patterns can tolerate some differences, but this generally introduces additional complexity and computational cost.

### 3.2. Static Analysis

Static analysis attempts to reason about the possible behavior of a program without executing it.

The most important concepts you need to understand are:
- Soundness.
- Precision.
- Overapproximation.
- Undecidability.
- Abstract interpretation.
- Control-flow reconstruction.
- Analysis cost.

#### 3.2.1. Soundness

An analysis is considered **sound**, in the sense used by the paper for static analysis, when it accounts for every possible execution relevant to its analysis objective.

Imagine an analysis that tries to identify every possible control-flow transition.

If it misses a transition that can occur during execution, it is not sound with respect to that objective.

A sound analysis may still include transitions that never actually occur.

#### 3.2.2. Overapproximation

Static analysis generally cannot determine every possible behavior of arbitrary programs precisely.

It therefore often represents a larger set of behaviors than those that actually occur.

Mathematically, if:

- \(B\) is the set of actual behaviors.
- \(S\) is the set of behaviors predicted by a sound static analysis.

Then:

$B \subseteq S$

Every actual behavior is included, but additional impossible behaviors may also appear in the analysis result.

For example:

```
Actual possible execution paths:

A → B
A → C


Static analysis result:

A → B
A → C
A → D
A → E
```

The additional paths may be impossible during actual execution.

This is known as **overapproximation**.

**Consequence: false positives**

An analyzer may report a potential problem on a path that cannot actually be executed.

For example, a static vulnerability detector may identify a possible invalid memory access that can never occur because of conditions elsewhere in the program.

**Precision**
Precision refers to how closely the analysis result corresponds to the relevant actual behavior.

A more precise static analysis generally includes fewer spurious possibilities.

| Analysis               | Characteristics                                                    |
| ---------------------- | ------------------------------------------------------------------ |
| Sound but imprecise    | Includes actual behavior but potentially many impossible behaviors |
| Sound and more precise | Includes actual behavior with fewer spurious possibilities         |
| Unsound                | May omit actual possible behaviors                                 |

Improving precision frequently requires additional computational resources.

Practical analysis tools may compromise on soundness to remain useful and scalable.

#### 3.2.3. Undecidability

A fundamental limitation of general program analysis is that certain questions cannot be answered algorithmically for every possible program.

For example, the halting problem establishes that no general algorithm can determine correctly for every arbitrary program and input whether execution eventually terminates.

Consequently, a universally precise and terminating analyzer for arbitrary nontrivial program behavior is not generally achievable.

This does not mean that analysis cannot succeed for particular programs or restricted classes of behavior.

It means that general analysis involves unavoidable theoretical limitations.

#### 3.2.4. Control-Flow Reconstruction

The paper compares three approaches for disassembling executable code.

**Linear Sweep Disassembly**

Linear sweep proceeds through a binary representation sequentially and interprets bytes as instructions.

```
Byte sequence
     ↓
Instruction 1
     ↓
Instruction 2
     ↓
Instruction 3
```

Its limitation is that it does not sufficiently reason about which bytes represent executable code and which represent data or unreachable regions.

The paper considers a pure linear sweep to be closer to pattern matching than full semantic static analysis.

**Recursive Traversal Disassembly**
Recursive traversal follows potential control transfers to identify reachable instructions.

It therefore reasons more explicitly about program control flow.

However, indirect branches can present difficulties because their destinations may depend on values computed during runtime.

**Disassembly Through Abstract Interpretation**
Abstract interpretation can reason systematically about possible values and program states to reconstruct potential control-flow destinations.

It is generally more sophisticated than simple traversal but may require substantially more computational resources.

**Comparison**

| Approach                | Main advantage                           | Main limitation                                    |
| ----------------------- | ---------------------------------------- | -------------------------------------------------- |
| Linear sweep            | Fast and straightforward                 | May incorrectly interpret code and data            |
| Recursive traversal     | Considers branch relationships           | May struggle with indirect control transfers       |
| Abstract interpretation | Can reason about possible runtime states | Higher computational cost and possible imprecision |

#### 3.2.5. Abstract Interpretation

This is an important concept for advanced reverse engineering and program analysis.

Abstract interpretation replaces the potentially enormous set of concrete program states with a simpler mathematical representation.

Instead of tracking every exact possible value, the analyzer may track a property describing a group of possible values.

For example:

```
Concrete possible values:

x = 2
x = 4
x = 6
x = 8

Abstract representation:

x is even
```

Alternatively:

```
Concrete possible values:

x = 2, 4, 6, 8

Interval abstraction:

2 ≤ x ≤ 8
```

The interval abstraction is less precise because it also includes values that might not actually be possible.

However, it is easier to manipulate computationally.

**Abstract domain**
An abstract domain determines how information is represented by the analyzer.

Examples include:

| Abstract domain      | Information tracked                 |
| -------------------- | ----------------------------------- |
| Intervals            | Minimum and maximum possible values |
| Signs                | Positive, negative or zero          |
| Parity               | Even or odd                         |
| Constant propagation | Whether a value is a known constant |

These examples are explanatory background for understanding the paper's discussion.

**Relationship to obfuscation**
From a conceptual perspective, the paper argues that obfuscation can reduce the precision of a particular static analysis.

An analysis that works effectively on one representation may lose precision when applied to a different representation of the same computation.

A more sophisticated or specifically adapted analysis may recover that precision, but doing so may increase development or computational costs.

#### 3.2.6. Analysis Platforms

The paper identifies several research platforms for binary analysis.

|Platform|General purpose|
|---|---|
|CodeSurfer/x86|Static analysis of x86 executable code|
|Jakstab|Binary analysis and control-flow reconstruction|
|BAP|Binary analysis using program abstractions and intermediate representations|

A particularly important concept is the **Intermediate Representation (IR)**.

Instead of implementing every analysis directly against the instructions of a specific processor architecture, tools may translate those instructions into a simpler representation.

```
Machine instructions
         ↓
Intermediate Representation
         ↓
Program analysis
```

This can simplify the implementation of analyses across different instruction sets and abstractions.

**Main static analysis conclusion**

The authors observe that:

- Obfuscation can reduce analysis precision.
- Analysis tools depend on assumptions about executable structure.
- Some obfuscations invalidate those assumptions.
- Targeted analyzers can often recover information lost through a known transformation.
- Developing such analyzers may require considerable manual effort.

Consequently, obfuscation resistance is partly a function of the capabilities and resources of the analyzer.




### 3.3. Dynamic Analysis

Dynamic analysis observes actual program execution.

It may collect information directly during runtime or analyze previously recorded execution traces.
#### 3.3.1. Execution Traces

An execution trace is a record of events occurring during a program execution.

Depending on the analysis objective, it can contain information about:

- Executed instructions.
- Function invocations.
- Memory accesses.
- Runtime values.
- System calls.
- Data propagation.
- Control-flow transitions.

Unlike static analysis, a trace provides information about an actual execution rather than only reasoning about potential behavior.

#### 3.3.2. Underapproximation

Dynamic analysis generally observes only a subset of all possible program executions.

If:
- \(B\) is the set of actual possible behaviors.
- \(D\) is the set of behaviors observed dynamically.

Then, assuming ordinary executions and faithful observations:

$D \subseteq B$

Dynamic analysis may not discover every possible behavior because the required inputs or execution conditions have not been explored.

This is called **underapproximation**.

**Static versus dynamic analysis**

```
Static analysis:
Potentially includes more behavior than really exists.

Dynamic analysis:
Observes less behavior than potentially exists.
```

More formally, under the relevant soundness assumptions:

$D \subseteq B \subseteq S$

|Property|Static analysis|Dynamic analysis|
|---|---|---|
|Examines|Potential executions|Observed executions|
|Typical approximation|Overapproximation|Underapproximation|
|Main challenge|Precision|Coverage|
|Common limitation|False positives|Missed behavior|
|Resource trade-off|Precision versus cost|Coverage versus cost|

This is one of the most important comparisons in the entire paper.

The paper also notes that some dynamic techniques deliberately manipulate execution state, in which case observed behavior may not correspond to a normal feasible execution.

#### 3.3.3. Black-box, Gray-box and White-box Testing

Dynamic analysis must determine which inputs or execution conditions to explore.

The paper classifies testing approaches according to their knowledge of the target program.

| Category  | Available knowledge                                   |
| --------- | ----------------------------------------------------- |
| Black-box | Little or no knowledge of the internal implementation |
| Gray-box  | Partial internal knowledge or execution feedback      |
| White-box | Program structure and implementation information      |

**Black-box testing**: The analyzer interacts with the application through its available inputs and observes outputs.

**Gray-box testing**: The analyzer has some knowledge or feedback about internal behavior. Coverage information is a common example.

**White-box testing**: The analyzer can reason about the internal program structure to guide the selection of inputs and execution paths.

**Dissertation:** you are the original developer of the experimental software. Even if you restrict yourself to the distributed APK during a particular attempt, you still possess prior implementation knowledge. That must be disclosed separately in your methodology.
#### 3.3.4. Fuzzing

Fuzzing involves automatically generating or modifying inputs to explore program behavior.

The objective is frequently to discover previously unobserved behavior or faults.

The paper discusses both random input generation and more sophisticated techniques.

**Coverage-guided fuzzing**
Coverage-guided fuzzing uses information about executed program regions to guide the generation of further inputs.

```
Generate input
      ↓
Execute program
      ↓
Observe coverage
      ↓
Select further inputs
```

The paper mentions *AFL* as an example.

The limitation is that automatically exploring all interesting behavior can remain difficult, particularly for complex input requirements.
#### 3.3.5. Symbolic Execution

Symbolic execution is an important technique for reasoning about execution paths.

Instead of representing an input only through a concrete value, the analyzer represents it using a symbolic variable.

Consider a simple educational example:

```
if (x > 10) {
    return 1;
} else {
    return 0;
}
```

A traditional execution might use:

```
x = 5
```

Only one branch executes.

Symbolic execution represents `x` symbolically and reasons about the conditions associated with each branch.

```
Path A:
x > 10
Result: 1

Path B:
x ≤ 10
Result: 0
```

These conditions are known as **path constraints**.

**Constraint solver**
A constraint solver attempts to determine whether a collection of logical or mathematical constraints can be satisfied.

In the example above, both paths have satisfying inputs.

**Path explosion**

Real programs can contain large numbers of branches and loops.

With \(n\) independent binary decisions, the theoretical number of combinations may grow as:

$2^n$

This rapid growth is commonly known as the path explosion problem.

| Number of independent decisions | Potential combinations |
| ------------------------------: | ---------------------: |
|                               5 |                     32 |
|                              10 |                  1,024 |
|                              20 |              1,048,576 |
|                              30 |          1,073,741,824 |

Not all combinations are necessarily feasible, but the example illustrates why exhaustive exploration can become impractical.

Loops can introduce an unbounded number of potential execution paths.

**Limitations of symbolic execution**

The paper identifies several problems:

- Large numbers of execution paths.
- Difficult mathematical constraints.
- Limitations of constraint solvers.
- Unsupported program operations.
- Resource consumption.
- Incomplete exploration within finite time.

Symbolic execution is therefore powerful, but not a universal solution for program analysis.

#### 3.3.6. Concolic Execution

**Concolic execution** combines concrete and symbolic execution.

The term comes from:

```
CONCrete + symbOLIC
```

The analysis runs a program with concrete values while tracking symbolic constraints associated with its execution.

This information can help explore additional behavior.

The paper discusses concolic execution in the context of automated test generation and execution-path exploration.

Its limitations include path explosion and the ability of the constraint solver to reason about relevant operations.

#### 3.3.7. Taint Analysis

Taint analysis tracks how selected information propagates through a program.

A particular value is labeled as tainted, and the analyzer observes or reasons about the operations influenced by that value.

For example, in a benign input-validation analysis:

```
External input
      ↓
Marked as tainted
      ↓
Program operations
      ↓
Output or sensitive operation
```

This helps identify dependencies between inputs, computations and outputs.

Taint analysis can be performed statically or dynamically.

Dynamic taint analysis operates over observed executions and therefore inherits their coverage limitations.

**Data-flow analysis**

Data-flow analysis investigates how values are defined, modified and used across a program.

Taint analysis is a specialized form of information-flow reasoning.

Both are important foundations for understanding more sophisticated program-analysis research.