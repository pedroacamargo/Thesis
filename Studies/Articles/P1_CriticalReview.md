This paper explains in a high level view each type of defense for software protection:

- **Obfuscation**
- **Watermarking**
- **Tamper-Proofing**

It explains what is a Malicious Host Attacks: The attacker has full control of the application and is willing to exploit it in some way.

### Relevance to the Dissertation

This paper establishes the theoretical foundations for investigating client-side software protection in an offline-first Android application.

The malicious-host scenario is directly applicable to **Kouci**, where security-sensitive operations must execute on a device potentially controlled by an attacker.

The distinction between obfuscation and tamper-proofing supports the evaluation of R8 and local APK signing-certificate verification as separate protection mechanisms.

Furthermore, the discussion of obfuscation properties provides a conceptual basis for evaluating observed attack effort, functional preservation, and performance overhead.

### Limitations in the Context of This Dissertation

The paper was published in 2002 and therefore does not address modern Android execution environments, React Native, R8, Android Keystore, or reverse engineering assisted by large language models.

Its theoretical framework remains relevant, but complementary contemporary literature and experimental evidence are necessary to assess the effectiveness of these mechanisms against modern analysis techniques.

### Overall Relevance

Very high. This paper provides foundational concepts and terminology for the dissertation, although contemporary research is required to evaluate their applicability to modern Android protection mechanisms.