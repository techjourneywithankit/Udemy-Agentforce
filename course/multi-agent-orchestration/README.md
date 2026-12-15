# Udemy Module: Multi-Agent Orchestration in Agentforce

**Format:** 5 theory slides (about 15 minutes), then one concept demo (about 20 minutes). The demo explains a pre-built solution; it doesn't teach agent building.

**Audience:** learners who have built a basic Agentforce agent and know Agent Script subagents, actions, and variables.

| File                           | What it is                                                                       |
| ------------------------------ | -------------------------------------------------------------------------------- |
| [SLIDES.md](SLIDES.md)         | The 5 theory slides: on-slide content plus speaker notes                         |
| [DEMO_PLAN.md](DEMO_PLAN.md)   | Brightline Fiber walkthrough: read the script, run 3 conversations, read the trace |
| [demo/](demo/)                 | Three agent bundles (orchestrator + 2 specialists) and two Apex classes (one action per specialist) |

## Suggested Lecture Split

| #   | Lecture                                             | Source             | Min |
| --- | --------------------------------------------------- | ------------------ | --- |
| 1   | Multi-Agent Orchestration: Key Concepts             | Slides 1–5         | 15  |
| 2   | Demo: Reading an Orchestrator and One-Way Variables | Demo Parts 1–2     | 11  |
| 3   | Demo: Handoff Mode, and Comparing the Two Modes     | Demo Parts 3–4     | 7   |

## Official Sources

| Source                                       | URL                                                                                       |
| -------------------------------------------- | ----------------------------------------------------------------------------------------- |
| Agent Script Blocks (`connected_subagent`)   | https://developer.salesforce.com/docs/ai/agentforce/guide/ascript-blocks.html             |
| Agent Script Utils (`transition`, `escalate`) | https://developer.salesforce.com/docs/ai/agentforce/guide/ascript-ref-utils.html          |
| Multi-Agent Orchestration (Help)             | https://help.salesforce.com/s/articleView?id=ai.agent_multi_orch.htm&type=5               |
| Considerations (Help)                        | https://help.salesforce.com/s/articleView?id=ai.agent_multi_orch_consider.htm&type=5      |
| Authentication (Help)                        | https://help.salesforce.com/s/articleView?id=ai.agent_multi_orch_auth.htm&type=5          |
| Connect an Agent as a Subagent (Help)        | https://help.salesforce.com/s/articleView?id=ai.agent_multi_orch_connect.htm&type=5       |
| Remove a Connected Subagent (Help)           | https://help.salesforce.com/s/articleView?id=ai.agent_multi_orch_remove.htm&type=5        |
| Agent Script in Multi-Agent Solutions (Help) | https://help.salesforce.com/s/articleView?id=ai.agent_multi_orch_script.htm&type=5        |
| Troubleshoot Multi-Agent Solutions (Help)    | https://help.salesforce.com/s/articleView?id=ai.agent_multi_orch_troubleshoot.htm&type=5  |
| Agentic Patterns (Architect)                 | https://architect.salesforce.com/fundamentals/agentic-patterns                            |
| Enterprise Agentic Architecture (Architect)  | https://architect.salesforce.com/fundamentals/enterprise-agentic-architecture             |

The Help article bodies load through JavaScript and couldn't be extracted while preparing this material. Only their titles and structure were confirmed. Items that depend on them are marked `VERIFY`, and are listed at the end of [DEMO_PLAN.md](DEMO_PLAN.md).
