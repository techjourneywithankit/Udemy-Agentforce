# Theory: Multi-Agent Orchestration in 5 Slides

Each slide has **On the slide** (what learners see) and **Say this** (speaker notes). Target: about 15 minutes in total, then go straight into the demo in [DEMO_PLAN.md](DEMO_PLAN.md).

---

## Slide 1: Why One Agent Isn't Enough

**On the slide**

| One big agent                                   | Orchestrator + specialist agents                     |
| ----------------------------------------------- | ---------------------------------------------------- |
| Every team edits the same agent                 | Each team owns and releases its own agent            |
| 15+ subagents compete for every request         | The orchestrator only chooses between a few agents   |
| A billing change risks breaking tech support    | Agents are tested and versioned independently        |
| Tech support logic is copied into every channel | The same Tech Support agent serves web, app, and IVR |

> **Subagent** = a part of _your_ agent. **Connected subagent** = a _whole other agent_ you bring in.

**Say this**

- Most teams start with one agent and keep adding subagents. Subagents were called _topics_ until April 2026.
- That works until several teams need to change the same agent, or the same capability is needed on several channels.
- Multi-agent orchestration lets one **orchestrator agent** coordinate **independent specialist agents** in the same org. Salesforce describes a connected subagent as "a complete, independent agent with its own distinct expertise and identity", and it can have its own subagents.
- Rule of thumb: use a **subagent** when it's the same team, the same release cycle, and only this agent uses it. Use a **connected subagent** when another team owns it, it ships on its own schedule, or other channels reuse it.

---

## Slide 2: The Building Block: `connected_subagent`

**On the slide**

```agentscript
connected_subagent Brightline_Billing_Agent:
    label: "Billing Agent"
    target: "agent://Brightline_Billing_Agent"   # filled in by Agentforce Builder
    description: "Use for questions about the bill, charges, due dates, or payment extensions."
    loading_text: |
        Checking with our billing team...
    inputs:
        account_number: string = @variables.customer_account   # theirs = ours
    after_response:
        set @variables.billing_consulted = True
    delegate_escalation: False
```

| Property              | Required | What it does                                                         |
| --------------------- | -------- | -------------------------------------------------------------------- |
| `target`              | Yes      | Which agent to call. Set when you connect the agent in Builder       |
| `description`         | Yes      | How the orchestrator decides when to call this agent                 |
| `inputs`              |          | Passes orchestrator variables into the specialist's variables        |
| `loading_text`        |          | What the customer sees while the specialist works                    |
| `after_response`      |          | `if` / `set` / `transition` after the specialist replies             |
| `delegate_escalation` |          | Lets the specialist escalate to a human (handoff mode only)          |

**Say this**

- It's a top-level block, alongside `start_agent` and `subagent`.
- The `description` is your routing contract. Write it like a subagent description: say what's in scope, and what isn't if that's ambiguous.
- You don't type the `target` by hand. When you **connect an agent as a subagent in Agentforce Builder**, Builder writes this block for you. In the demo we'll read a script where this is already done.
- Under the hood, the compiler turns each `connected_subagent` into a **related agent node** in the agent graph.

---

## Slide 3: Two Modes: Supervisor vs Handoff

**On the slide**

```agentscript
reasoning:
    actions:
        # SUPERVISOR: call the specialist like a tool; the orchestrator stays in charge
        ask_billing: @connected_subagent.Brightline_Billing_Agent

        # HANDOFF: transfer the conversation to the specialist
        hand_off_to_tech_support: @utils.transition to @connected_subagent.Brightline_Tech_Support_Agent
```

|                        | Supervisor mode                         | Handoff mode                                    |
| ---------------------- | --------------------------------------- | ----------------------------------------------- |
| Syntax                 | `@connected_subagent.X`                 | `@utils.transition to @connected_subagent.X`    |
| Who is in control      | Orchestrator routes and supervises      | Specialist takes over the conversation          |
| Human escalation       | Only from the orchestrator              | From the specialist, if `delegate_escalation: True` |
| Pattern name           | **Orchestrator** pattern                | **Operator** pattern                            |
| Use when               | Short Q&A, combining several specialists | Long, multi-turn troubleshooting               |

**Say this**

- This is the most important slide. Same block, two ways to use it.
- **Supervisor** is like asking a colleague a question and relaying the answer. You're still the customer's point of contact.
- **Handoff** is like transferring the call. The specialist now drives the conversation.
- Salesforce's Architect site names these the **Orchestrator** pattern (stays first point of contact and combines responses) and the **Operator** pattern (routes to the right specialist or human).
- HyperClassifier, the fast routing model, can do **handoff** transitions only. It can't call a connected agent in supervisor mode.

---

## Slide 4: Context and Control Across Agents

**On the slide**

1. **Variables flow one way:** orchestrator → specialist, through `inputs`. Nothing comes back as variables.
2. **Left side = their variable, right side = yours:** `account_number: string = @variables.customer_account`. The specialist must declare `account_number` as a `mutable` variable with `visibility: "External"`. Internal variables are invisible to the orchestrator, and the inputs mapping fails with "has no variables defined".
3. **`after_response`** runs after the specialist has replied: branch with `if`, record with `set`, chain to the next agent with `transition`.
4. **Escalation lives in one place.** By default it's the orchestrator. With `delegate_escalation: True` in handoff mode, it can be the specialist.
5. **Verify once, at the front door.** Pass only trusted values (such as a verified account number) to specialists.

**Say this**

- Because data flows one way, design specialists so they can work with what they're given, and still ask the customer when they're run on their own channel.
- `after_response` is how you build a pipeline: "after billing answers, mark it", or "after tech support, send them to retention". Anything after a `transition` in that block is skipped.
- Security point: specialists trust the inputs the orchestrator gives them. Do identity checks in the orchestrator, and only pass values that came from a verified action output, not from free text.

---

## Slide 5: Where This Fits, and What to Watch For

**On the slide**

**Orchestration archetypes (Salesforce Architect)**

- **SOMA**: Single Org, Multiple Agents. _This is what `connected_subagent` does today._
- **MOMA**: Multiple Orgs, Multiple Agents, coordinated through the A2A protocol.
- **Multi-vendor A2A**: a Salesforce supervisor coordinating non-Salesforce agents (or MuleSoft-led).

**Before you build**

- Each specialist is a real agent: its own agent user, permissions, tests, and version.
- Every hop costs latency. Use `loading_text`, and don't chain agents you don't need.
- Read the Help **Considerations** and **Authentication** articles for current limits.
- Test routing: write utterances for each specialist plus ambiguous and off-topic ones.

**Say this**

- Salesforce's maturity rubric puts routing and delegation patterns at **Level 2** and orchestration patterns at **Level 3**. Most teams should master Level 2 first.
- MOMA and A2A are the next step, crossing orgs and vendors. Today's course stays within one org.
- `VERIFY` before recording: read https://help.salesforce.com/s/articleView?id=ai.agent_multi_orch_consider.htm&type=5 and add the current limits (number of connected agents, supported agent types, channels, licensing) to this slide.
- Now let's build it.
