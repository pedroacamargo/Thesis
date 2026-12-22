# Timeline 1

**Date:** 02/11/2026 - 22/11/2026

- [x] Identify mandatory requirements.
- [x] Create the dissertation GitHub repository.
- [x] Document the Kouci architecture.
- [x] Identify the data and license flows in the Kouci ecosystem.
- [x] Write the threat model.
- [x] Study STRIDE, data-flow diagrams and trust boundaries.
- [x] Document the STRIDE threat analysis.
- [x] Study x86-64 Assembly fundamentals.
- [x] Study Control Flow Hijacking and CET/IBT.

# Timeline 2 - Static Reverse Engineering

**Date:** 22/11/2026 - 21/12/2026

- [x] List relevant tools and techniques for APK reverse engineering and obfuscated-code analysis.
- [x] Inventory every article in Assets/ and create a reading matrix.
- [x] Read and summarize the mandatory starting references; schedule remaining articles by relevance.
- [x] Develop Kouci Android v1.1.1 and release it by 28/11/2026.
- [x] Complete at least two Android reverse-engineering crackmes.
- [ ] Extract and analyze a Kouci APK.
- [ ] Analyze obfuscated code in a Kouci APK.
- [ ] Check how to obfuscate code in React Native with R8.
- [ ] Prepare a rooted Android testing environment, if compatible with the device and study requirements.
- [ ] Record the Android version, device model, bootloader status and available instrumentation capabilities.

**Deliverables:** `Studies/Android/Static-Reverse-Engineering.md` and `Studies/Android/Tools.md.`

---
## Timeline 3 - Preliminary Dissertation Sprint

**Date:** 21/12/2026 – 03/01/2027

### Monday, December 21st - Reorganization

- [x] Review the detailed dissertation proposal.
- [x] Review the completed STRIDE threat model.
- [x] Review existing article summaries.
- [x] Organize references into a BibTeX file.
- [x] Create the preliminary dissertation LaTeX project.
- [x] Create the document structure.
- [x] Write the research problem in one paragraph.
- [x] Define the main research questions.
- [x] Identify missing knowledge required for the state of the art.

**Deliverable:** `Preliminary dissertation skeleton and organized bibliography.`
### Tuesday, December 22nd - Software Protection Fundamentals

Study the following concepts:

- [ ] Software protection.
- [ ] White-box attacker models.
- [ ] Code obfuscation.
- [ ] Tamper-proofing.
- [ ] Software watermarking.
- [ ] Software encryption.
- [ ] Static versus dynamic protection.
- [ ] Fundamental limitations of client-side security.

| Topic                    | What you need to establish                                         |
| ------------------------ | ------------------------------------------------------------------ |
| Software protection      | Why client-side protection is difficult                            |
| Threat modeling          | What capabilities the attacker possesses                           |
| Obfuscation              | How code transformations affect analysis                           |
| Anti-tampering           | How applications detect unauthorized modifications                 |
| Reverse engineering      | How attackers analyze protected applications                       |
| Android security         | What protection mechanisms Android provides                        |
| Cryptographic protection | What Keystore protects and what it cannot protect                  |
| Experimental methodology | How protection effectiveness can be evaluated                      |
| AI-assisted RE           | How emerging analysis techniques might affect existing protections |

Review the two fundamental papers from your proposal:

| Paper                        | Focus                                                    |
| ---------------------------- | -------------------------------------------------------- |
| Collberg & Thomborson (2002) | Software protection, tamper-proofing and obfuscation     |
| Schrittwieser et al. (2016)  | Evolution of obfuscation and program-analysis techniques |

**Writing tasks:**

- [ ] Write the introduction.
- [ ] Write the context and motivation.
- [ ] Write the problem definition.
- [ ] Write the software protection fundamentals section.

**Deliverable:** `Introduction and first technical background section.`
### December 23rd - Android Architecture and Reverse Engineering

- [ ] Understand the APK structure.
- [ ] Understand AndroidManifest.xml.
- [ ] Understand DEX bytecode.
- [ ] Understand Smali.
- [ ] Understand ART and its relationship with Dalvik.
- [ ] Understand Java/Kotlin compilation.
- [ ] Understand JNI and native libraries at a conceptual level.
- [ ] Understand Android application sandboxing.
- [ ] Understand Android application signing.
- [ ] Understand static versus dynamic Android analysis.

**Practical work:**

- [ ] Extract an APK from your own Kouci build.
- [ ] Inspect its internal structure.
- [ ] Identify DEX files, resources, native libraries and JavaScript assets.
- [ ] Document your observations.

**Writing tasks:**

- [ ] Write the Android architecture section.
- [ ] Write the reverse-engineering fundamentals section.
- [ ] Describe the relevant analysis tools and techniques.

**Deliverable:** `Android and RE technical background.`

You do not need to master every tool today. The objective is to understand where each tool fits.
### Thursday, December 24th - React Native and R8

This deserves special attention because Kouci uses React Native.

- [ ] Study the React Native Android compilation process.
- [ ] Understand the distinction between Java/Kotlin code and JavaScript code.
- [ ] Understand the role of Hermes, if enabled in your build.
- [ ] Study R8 and ProGuard rules.
- [ ] Understand shrinking, optimization and obfuscation.
- [ ] Determine which parts of Kouci are affected by R8.
- [ ] Identify which parts are outside R8's direct scope.
- [ ] Write the R8 state-of-the-art section.

**Critical research question:**

> If Kouci's license-validation logic resides in JavaScript or Hermes bytecode, does applying R8 meaningfully protect that logic?

R8 primarily operates on JVM bytecode compiled into DEX. It should not be assumed to directly obfuscate React Native JavaScript or Hermes bytecode.

This could have significant implications for your experimental design. You need to verify where the security-sensitive logic actually resides.

**Deliverable:** `Studies/Android/React-Native-Obfuscation.md`

### Friday, December 25th — Christmas

**Rest day.**
### Saturday, December 26th - APK Signing and Anti-Tampering

- [ ] Study Android signing mechanisms.
- [ ] Understand APK signatures and certificates.
- [ ] Understand the distinction between OS-enforced signing and application-level certificate verification.
- [ ] Study application repackaging.
- [ ] Study integrity verification.
- [ ] Understand the limitations of local integrity checks.
- [ ] Review OWASP MASVS-RESILIENCE.
- [ ] Review relevant OWASP MASTG testing categories.
- [ ] Study the `PackageManager.hasSigningCertificate()` mechanism.

**Writing tasks:**

- [ ] Write the APK-signing background section.
- [ ] Write the anti-tampering state-of-the-art section.
- [ ] Explain the motivation for the certificate-verification variant.

**Deliverable:** Anti-tampering literature section.

### Sunday, December 27th - Android Keystore and Data Protection

- [ ] Study symmetric encryption.
- [ ] Review authenticated encryption and AES-GCM.
- [ ] Understand Android Keystore architecture.
- [ ] Understand non-exportable cryptographic keys.
- [ ] Understand Trusted Execution Environments.
- [ ] Understand StrongBox.
- [ ] Study key-use authorization.
- [ ] Understand hardware-backed versus software-backed keys.
- [ ] Understand the distinction between data at rest and data in use.
- [ ] Understand the limitations of encryption when the application process is compromised.

Your supervisor specifically identifies Keystore key protection and plaintext exposure during processing as distinct issues that the dissertation must investigate. Leituras-de-partida-da-proposta-de-tese-escolhida.txt

**Writing tasks:**

- [ ] Write the local data protection section.
- [ ] Write the Android Keystore section.
- [ ] Explain the two data-recovery scenarios.

**Deliverable:** Complete initial draft of the mandatory technical background and state of the art.

---

### Monday, December 28th — Related Work and Research Gap

- [ ] Review your literature matrix.
- [ ] Identify the research questions addressed by each relevant paper.
- [ ] Identify the methodologies used in related work.
- [ ] Compare protection techniques studied by different authors.
- [ ] Compare existing evaluation metrics.
- [ ] Identify limitations in existing studies.
- [ ] Identify how your dissertation relates to existing work.
- [ ] Write a short section about emerging AI-assisted reverse engineering.
- [ ] Distinguish mandatory research from potential extensions.

**Deliverable:** Complete related-work chapter.

Do not claim that nobody has previously investigated your research problem unless you have conducted a sufficiently comprehensive literature search.

A defensible contribution can be a controlled empirical evaluation of existing protections in a specific offline-first Android context.

### Tuesday, December 29th - Threat Model and Methodology

You already have a significant advantage here because your STRIDE threat model is completed.

- [ ] Adapt the existing threat model into the report.
- [ ] Describe the protected assets.
- [ ] Describe attacker capabilities.
- [ ] Describe the trust boundaries.
- [ ] Include the relevant data-flow diagrams.
- [ ] Define the licensing attack objective.
- [ ] Define the data-recovery objective.
- [ ] Describe the Android testbench.
- [ ] Describe the baseline and three independent protection variants.
- [ ] Describe the separate calibration pilot.
- [ ] Explain the planned experimental protocol.
- [ ] Describe attack-effort metrics.
- [ ] Describe defender-cost metrics.
- [ ] Explain the limitations of being both developer and analyst.

**Deliverable:** Threat model and proposed methodology chapters.

### Wednesday, December 30th - Contributions and Complete Draft

- [ ] Define expected scientific contributions.
- [ ] Define expected technical artifacts.
- [ ] Write the proposed work plan.
- [ ] Include a timeline until June.
- [ ] Write the conclusion.
- [ ] Write the abstract.
- [ ] Review the research questions.
- [ ] Verify alignment with the supervisor's proposal.
- [ ] Generate the first complete PDF.
- [ ] Send the draft to the supervisor for feedback, if appropriate.

**🔴 MILESTONE: Complete preliminary dissertation draft.**

### Thursday, December 31st - Academic Review

- [ ] Review every chapter.
- [ ] Check that technical claims have references.
- [ ] Check citation consistency.
- [ ] Remove unsupported claims.
- [ ] Check terminology.
- [ ] Correct grammar and formatting.
- [ ] Review all figures and tables.

### Friday, January 1st - New Year

**Rest day.**

Optional light reading or reviewing presentation ideas.

### Saturday, January 2nd - Final Review

- [ ] Incorporate available supervisor feedback.
- [ ] Verify the submission requirements.
- [ ] Review the abstract and conclusion.
- [ ] Check all references.
- [ ] Verify that the PDF compiles without errors.
- [ ] Check the document visually.
- [ ] Prepare the final submission file.
- [ ] Submit the report early if possible.

### Sunday, January 3rd - Submission Deadline

- [ ] Apply essential corrections only.
- [ ] Submit the preliminary dissertation.
- [ ] Verify successful submission.
- [ ] Archive the submitted version in Git.

**🔴 MILESTONE: Preliminary dissertation submitted.**

|Date|Main topic|Hours|
|---|---|--:|
|21 Dec|Organization and research questions|4–5|
|22 Dec|Software protection|5–6|
|23 Dec|Android architecture and RE|5–6|
|24 Dec|React Native and R8|2–3|
|25 Dec|Rest|0|
|26 Dec|Signing and anti-tampering|4–5|
|27 Dec|Keystore and data protection|5–6|
|28 Dec|Related work|5–6|
|29 Dec|Threat model and methodology|5–6|
|30 Dec|Complete draft|5–6|
|31 Dec|Academic review|2–3|
|1 Jan|Rest|0|
|2 Jan|Final review|3–4|
|3 Jan|Submission|1|
|**Total**||**46–57 hours**|

---