# Shopping Agent

A small prototype exploring **agentic commerce** — an AI shopping assistant built with a local, free LLM, that can search a product catalog, manage a cart, and complete checkout using a real (test-mode) Stripe payment.

Built as a learning project to understand how MCP (context/data access) and ACP-style (cart/checkout) patterns work together in an agent-driven commerce flow.

## Tech stack

- **Rails 8** + SQLite
- **RubyLLM** — LLM integration, chat persistence (`acts_as_chat`), tool calling
- **RubyUI** — Tailwind-based UI components
- **Ollama** (local, free) — running `qwen2.5:7b` for tool-calling reliability
- **Stripe** (test mode) — card enrollment (Elements) + PaymentIntent for checkout

## Features

- **Card enrollment** — tokenizes a card via Stripe Elements; the app never touches raw card numbers, only a Stripe payment method reference
- **Product discovery** — the agent searches a real product catalog via a tool call (no hallucinated products)
- **Cart management** — add/view items, quantities accumulate correctly
- **Checkout** — validates cart + payment method, creates a real Stripe PaymentIntent, persists the order

## Setup

### 1. Install dependencies

```bash
bundle install
bin/rails db:create db:migrate db:seed
```

### 2. Local LLM (Ollama)

```bash
brew install ollama
ollama serve
ollama pull qwen2.5:7b
```

### 3. Environment variables

Create a `.env` file:

```
STRIPE_PUBLISHABLE_KEY=pk_test_...
STRIPE_SECRET_KEY=sk_test_...
```

Get test keys from your [Stripe Dashboard](https://dashboard.stripe.com/test/apikeys) (test mode, no real charges).

### 4. Run

```bash
bin/dev
```

Visit `http://localhost:3000`.

## Trying it out

1. Go to `/payment_methods/new` and add a test card: `4242 4242 4242 4242`, any future expiry, any CVC.
2. On the home page, chat with the agent, e.g.:
   > I want to buy a birthday gift for my teenage niece who loves sports, budget $150
3. Confirm adding the item to the cart, then say "checkout" to complete the purchase.

## Known limitations

- Runs on a small local model for zero API cost — responses can be slow (5–15s) and occasionally the model answers from its own instructions instead of actually calling a tool. Critical actions (checkout, payment method check) are partially mitigated with forced tool-calling (`choice:`), but this isn't bulletproof.
- Product catalog is a handful of seeded items, not a real catalog integration.
- No authentication yet — a single hardcoded test user.
- Out of scope for this prototype: A2A and UCP protocols (see project notes).

## License

Personal learning project — no license specified.
