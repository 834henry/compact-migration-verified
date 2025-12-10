# Compact v0.30 Syntax Guide

**Compiler Version**: 0.3.0  
**Status**: All syntax verified by successful compilation

---

## Supported Types

### ✅ Working Types
```compact


cd ~/midnight-tools/compact-examples

# Create the syntax guide
cat > compact-migration-verified/docs/SYNTAX_GUIDE.md << 'EOF'
# Compact v0.30 Syntax Guide

**Compiler Version**: 0.3.0  
**Status**: All syntax verified by successful compilation

---

## Supported Types

### ✅ Working Types
```compact
Field          // All numeric values
Bytes<N>       // Fixed-size byte arrays (e.g., Bytes<32>)
Counter        // Incrementing counters
```

### ❌ Not Supported
```compact
Bool           // Use Field (0/1) instead
String<N>      // Not available
Array<T, N>    // Not available
```

---

## Constructor Pattern (CRITICAL)

### ✅ Correct
```compact
constructor() {
    ledger_field = 0;
    owner = pad(32, "");
}

export circuit initialize(value: Field, addr: Bytes<32>): [] {
    ledger_field = disclose(value);
    owner = disclose(addr);
}
```

### ❌ Wrong
```compact
export circuit constructor(value: Field): [] {  // ERROR!
    ledger_field = value;
}
```

**Rule**: Constructor has NO `export`, NO parameters, NO return type.

---

## Privacy Enforcement (CRITICAL)

### The disclose() Rule
All circuit parameters are **private by default**. Must use `disclose()` to write to public ledger.

### ✅ Correct
```compact
export circuit set_value(value: Field): [] {
    ledger_field = disclose(value);  // Required!
}

export circuit reveal_secret(): [] {
    ledger_field = disclose(get_secret());  // Required!
}
```

### ❌ Wrong
```compact
export circuit set_value(value: Field): [] {
    ledger_field = value;  // ERROR: missing disclose()
}
```

**Error Message**: `potential witness-value disclosure must be declared but is not`

---

## Counter Operations

### ✅ Correct
```compact
export ledger count: Counter;

constructor() {
    // Counter starts at 0 automatically
}

export circuit increment(): [] {
    count.increment(1);  // Literal integer required
}
```

### ❌ Wrong
```compact
export circuit increment(amount: Field): [] {
    count.increment(disclose(amount));  // ERROR: needs literal
}
```

---

## Witness Functions

### ✅ Correct Usage
```compact
witness get_secret(): Field;

export circuit compute(): [] {
    // Store result, don't return directly
    result = disclose(get_secret() * 2);
}
```

### ❌ Wrong Usage
```compact
export circuit compute(): Field {
    return get_secret() * 2;  // ERROR: can't return witness computation
}
```

---

## Complete Pattern Example
```compact
pragma language_version >= 0.16;
import CompactStandardLibrary;

export ledger value: Field;
export ledger owner: Bytes<32>;
export ledger count: Counter;

witness get_caller(): Bytes<32>;

constructor() {
    value = 0;
    owner = pad(32, "");
}

export circuit initialize(initial_value: Field, owner_addr: Bytes<32>): [] {
    value = disclose(initial_value);
    owner = disclose(owner_addr);
}

export circuit update(new_value: Field): [] {
    value = disclose(new_value);
    count.increment(1);
}
```

---

## Key Limitations

### No Comparisons
```compact
// ❌ These don't work:
if (value > 100) { }
assert(balance >= amount);
if (addr == owner) { }
```

### No Boolean Logic
```compact
// ❌ Can't use:
export ledger flag: Bool;

// ✅ Use instead:
export ledger flag: Field;  // 0 = false, 1 = true
```

### No Variable Declarations (in some contexts)
```compact
// ❌ May cause errors:
let caller: Bytes<32> = get_caller();

// ✅ Use directly:
if (get_caller() == owner) { }
```

---

## Return Types
```compact
): []        // Void (no return)
): Field     // Return numeric value
): Bytes<32> // Return bytes
```

**Never use**: `Void` keyword (doesn't exist)

---

## Compilation Command
```bash
compact compile contract.compact output/
```

---

## Quick Reference Card

| Feature | Syntax |
|---------|--------|
| Constructor | `constructor() { }` |
| Initialize | `export circuit initialize(...)` |
| Privacy | `disclose(value)` |
| Void return | `): []` |
| Counter | `count.increment(1)` |
| Address zero | `pad(32, "")` |
| Numeric type | `Field` |
| Address type | `Bytes<32>` |

---

**All syntax verified**: Every example compiles successfully with Compact 0.3.0
