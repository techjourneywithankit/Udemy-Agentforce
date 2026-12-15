# Demo Script: Brightline Fiber Concierge

A concept walkthrough, not a build tutorial. The agents are already built and connected before you record. On camera you **read the scripts, run two conversations, and point at the trace**. Running time is about 20 minutes, in 5 parts.

Each part has:

- 🖥️ **Show**: what's on screen
- 🎙️ **Say**: what to say (word for word, or adapt it)
- ⌨️ **Type**: what to type in the preview
- 👉 **Point at**: what to highlight

---

## The Solution at a Glance

```mermaid
%%{init: {'theme':'neutral'}}%%
graph LR
    U[Customer] --> C["Concierge (orchestrator)<br/>customer_account"]
    C -->|"SUPERVISOR mode<br/>account_number = customer_account"| B["Billing Agent<br/>action: get_bill_summary"]
    C -->|"HANDOFF mode<br/>account_number = customer_account"| T["Tech Support Agent<br/>action: check_area_outage"]
    B -.->|"bill_summary NOT sent back"| C
    T -.->|"outage_status NOT sent back"| C
```

| Agent                           | Mode       | Its one action               | Receives         | Keeps to itself               |
| ------------------------------- | ---------- | ---------------------------- | ---------------- | ----------------------------- |
| `Brightline_Concierge`          | —          | none (just asks for the account) | —            | `customer_account` (sends it) |
| `Brightline_Billing_Agent`      | Supervisor | `get_bill_summary`           | `account_number` | `bill_summary`                |
| `Brightline_Tech_Support_Agent` | Handoff    | `check_area_outage`          | `account_number` | `outage_status`               |

**Demo customers:**

| Account   | Bill                             | Outage                                             |
| --------- | -------------------------------- | -------------------------------------------------- |
| `BF-1001` | $99.99, including a $10 late fee | None, so Tech Support troubleshoots                |
| `BF-1002` | $64.99, no extra charges         | **Active**: fiber cable damaged, fixed by 6:00 PM  |

---

## Part 1: The Story (2 min)

🖥️ **Show:** the diagram above.

🎙️ **Say:**

> "Meet Brightline Fiber, a home internet company. Like most companies, it has different teams. The Billing team built a Billing Agent that explains your bill. The Network team built a Tech Support Agent that checks for outages and helps you fix your connection.
>
> Each team owns its own agent, tests it, and releases it on its own schedule. Now the website needs **one** chat window. We're not going to copy both agents into a third, giant agent. Instead, we build a small **Concierge** that sits in front and brings in the right agent at the right time. That's multi-agent orchestration."

---

## Part 2: Read the Concierge Script (6 min)

🖥️ **Show:** `Brightline_Concierge.agent`. Scroll slowly and stop at three places.

### Stop 1: The Concierge's own variable

```agentscript
variables:
    customer_account: mutable string = ""
```

🎙️ **Say:**

> "The Concierge has no actions at all. Its only job is to ask for the account number once, store it here, and decide who to bring in."

### Stop 2: The connected subagents and their `inputs`

```agentscript
connected_subagent Brightline_Billing_Agent:
    target: "agent://Brightline_Billing_Agent"
    description: "Billing specialist. Use for questions about the bill, charges, or due dates."
    inputs:
        account_number: string = @variables.customer_account
```

🖥️ **Show:** draw or overlay this.

```text
   Billing Agent's variable          Concierge's variable
   ───────── LEFT ─────────    =    ───────── RIGHT ─────────
        account_number         ←       @variables.customer_account
```

🎙️ **Say:**

> "This block is a whole other agent plugged into ours. Builder filled in the `target` when we connected it. The `description` is how the Concierge decides when to call it.
>
> Now the important line: `inputs`. The **left** side is a variable in the **Billing Agent**. The **right** side is a variable in the **Concierge**. I gave them different names on purpose, so you can see which side is which."

🖥️ **Show:** switch to `Brightline_Billing_Agent.agent` and highlight:

```agentscript
account_number: mutable string = ""
    description: "The customer's Brightline account number"
    visibility: "External"
```

> "Here it is on the other side. The Billing Agent declares `account_number`, and two things matter. It's `mutable`, so it can receive a value. And it's `visibility: "External"`, which opens it up to callers. Leave that out and the orchestrator won't compile: it says the target agent has no variables defined, because internal variables are invisible from outside.
>
> And notice the arrow only points one way. Salesforce's documentation is explicit: variables are passed in one direction only, from the orchestrator agent to the connected subagent. Nothing comes back as a variable. Keep that in mind; we'll prove it in a minute."

🖥️ **Show:** back in the Concierge, point at the Tech Support block.

> "Tech Support is plugged in exactly the same way, with the same `inputs` line."

### Stop 3: Two ways to use a connected subagent

```agentscript
ask_billing: @connected_subagent.Brightline_Billing_Agent                                         # SUPERVISOR
hand_off_to_tech_support: @utils.transition to @connected_subagent.Brightline_Tech_Support_Agent  # HANDOFF
```

🎙️ **Say:**

> "Here's the only real difference between the two. Billing is called like a tool. That's **supervisor** mode: the Concierge asks Billing a question, gets the answer, and stays in charge. Tech Support is a `transition`. That's **handoff** mode: like transferring a phone call, Tech Support takes over.
>
> And both have `available when customer_account is not empty`, so the Concierge can't bring anyone in until it has an account number."

---

## Part 3: Supervisor Mode with Billing (5 min)

🖥️ **Show:** start a preview of `Brightline_Concierge` with the trace panel open.

| ⌨️ Turn | Type                           | Expected                                                             |
| ------- | ------------------------------ | -------------------------------------------------------------------- |
| 1       | `Why is my bill so high?`      | Concierge asks for the account number                                |
| 2       | `BF-1001`                      | Billing explains $99.99: plan $79.99 + router $10 + **late fee $10** |
| 3       | `Also my Wi-Fi keeps dropping` | Concierge routes to Tech Support (still in charge after Billing)     |

🎙️ **Say after turn 1:**

> "It didn't call Billing yet. No account number, so both routes are hidden. That's the `available when` gate."

👉 **Point at the trace after turn 2:**

1. **Concierge:** `capture_account` set `customer_account = BF-1001`.
2. **Concierge:** `ask_billing` was called **as a tool**. That's supervisor mode.
3. **Billing Agent:** `account_number = BF-1001`. 🎙️ _"Billing never asked the customer for it. It arrived through `inputs`. That's the one-way pass."_
4. **Billing Agent:** `get_bill_summary` ran, and `bill_summary` was set **inside the Billing Agent**.
5. **Concierge:** 🎙️ _"Now look at the Concierge's variables. There's no `bill_summary`. The Concierge only knows what Billing said in its reply. That's the 'one way' part."_

🎙️ **Say after turn 3:**

> "Because Billing was in supervisor mode, the Concierge was still in charge, so it could send this new question to a different agent straight away."

---

## Part 4: Handoff Mode with Tech Support (5 min)

🖥️ **Show:** start a **fresh** preview session.

| ⌨️ Turn | Type                             | Expected                                                                    |
| ------- | -------------------------------- | --------------------------------------------------------------------------- |
| 1       | `My internet is completely down` | Concierge asks for the account number                                       |
| 2       | `BF-1002`                        | Handoff → Tech Support runs `check_area_outage`: outage, fixed by 6:00 PM  |
| 3       | `Is there anything I can do?`    | Tech Support: nothing to fix at home. Note **which agent** answered         |

👉 **Point at the trace after turn 2:**

1. **Concierge:** `hand_off_to_tech_support` is a **transition**, not a tool call. That's handoff mode.
2. **Tech Support:** `account_number = BF-1002`. 🎙️ _"Same `inputs` line, same one-way pass. It works the same way in both modes."_
3. **Tech Support:** `check_area_outage` ran, and `outage_status` was set **inside Tech Support**. Again, it's not in the Concierge.

👉 **Point at the trace after turn 3:** show which agent handled the turn.

🎙️ **Say:**

> "This is what handoff means in practice: Tech Support now owns the conversation."

_(Confirm this in your dry run, and adjust the line if the trace shows otherwise.)_

**Optional bonus:** repeat Part 4 with `BF-1001`. There's no outage, so Tech Support walks the customer through restarting the router. Same agent and same action, but a different result, driven by the data.

---

## Part 5: Wrap-Up (2 min)

🖥️ **Show:** this table.

| Question                                 | Supervisor (Billing)    | Handoff (Tech Support)                       |
| ---------------------------------------- | ----------------------- | -------------------------------------------- |
| How is it written?                       | `@connected_subagent.X` | `@utils.transition to @connected_subagent.X` |
| Did the specialist get `account_number`? | Yes, through `inputs`   | Yes, through `inputs`                        |
| Did its variable come back?              | No (`bill_summary`)     | No (`outage_status`)                         |
| Who's in charge afterwards?              | The Concierge           | The specialist                               |

🎙️ **Say:**

> "Let's recap. A connected subagent is a whole, independent agent that another team owns. You pass data **down** with `inputs`: left side is theirs, right side is yours, and it only flows one way. Answers come back as conversation, never as variables. And the mode decides who holds the conversation afterwards. Supervisor keeps the orchestrator in charge; handoff transfers it.
>
> That's multi-agent orchestration: small, focused agents, owned by different teams, working together behind one front door."

---

## Prep Before Recording (Not on Camera)

Already done in Udemy-Agentforce:

- [x] Apex `BrightlineGetBillSummary` and `BrightlineCheckAreaOutage` deployed
- [x] Both classes granted on `CasePriorityChecker231117446_Permissions` (assigned to the agent user)
- [x] Concierge, Billing, and Tech Support agents deployed as drafts, running as `caseprioritychecker@00ddm00000uoupi59916051.ext`

Still to do:

1. Publish and activate the Billing and Tech Support agents.
2. In Agentforce Builder, connect both to the Concierge as subagents. This replaces the placeholder `target` values with real ones. Keep the `inputs` and routing actions from `Brightline_Concierge.agent`.
3. Publish the Concierge.
4. Dry run Parts 3 and 4 and save the traces as a fallback.

## Verify in Your Dry Run

- [ ] Which agent answers the turn after a handoff (Part 4, turn 3)
- [ ] That the trace shows each specialist's `account_number`. If it doesn't, use the specialist's reply as proof: Billing shows BF-1001's bill without asking, and Tech Support reports BF-1002's outage.
- [ ] Whether specialists must be published and activated before Builder lists them (Help: _Connect an Agent as a Subagent_)

If you hit "Node does not have corresponding subagent" at runtime, reconnect the specialist in Builder so the `target` is regenerated. This is a known open issue with related-agent nodes (reported Feb 2026).
