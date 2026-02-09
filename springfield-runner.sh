#!/bin/bash
# Springfield Loop Runner v6.0 - Platform Builder Edition
# Usage: ./springfield-runner.sh <feature-name> [--max-iterations N] [--character CHARACTER]
#
# Characters: marge (FIRST - prompt optimizer), ralph, frink, lisa, homer, wiggum, smithers,
#             apu, barney, cbg, troy, burns, bob, maggie, selma, ned, quimby

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Configuration
FEATURE_NAME="${1:-}"
MAX_ITERATIONS=50
CHARACTER="marge"
SPRINGFIELD_DIR=".springfield"

# Parse arguments
shift || true
while [[ $# -gt 0 ]]; do
  case $1 in
    --max-iterations) MAX_ITERATIONS="$2"; shift 2 ;;
    --character) CHARACTER="$2"; shift 2 ;;
    --help|-h)
      echo "Springfield Loop Runner v6.0 - Platform Builder Edition"
      echo ""
      echo "Usage: ./springfield-runner.sh <feature-name> [options]"
      echo ""
      echo "Options:"
      echo "  --max-iterations N    Maximum iterations (default: 50)"
      echo "  --character NAME      Character to use (default: ralph)"
      echo ""
      echo "Characters:"
      echo "  marge     - Prompt Optimizer (ALWAYS FIRST)"
      echo "  ralph     - Implementation (brute force build)"
      echo "  frink     - Planning (analytical)"
      echo "  lisa      - Research (exploration)"
      echo "  homer     - Skill builder"
      echo "  wiggum    - Security review"
      echo "  smithers  - Code review"
      echo "  barney    - Usability testing"
      echo "  cbg       - QA verification"
      echo "  troy      - Documentation"
      echo "  burns     - Deployment"
      echo "  bob       - Root cause investigation"
      echo "  maggie    - Mobile development"
      echo "  selma     - Design review"
      echo "  ned       - UX review"
      echo "  quimby    - Decision routing"
      echo "  apu       - Performance testing"
      exit 0
      ;;
    *) echo "Unknown option: $1"; exit 1 ;;
  esac
done

# Validate feature name
if [ -z "$FEATURE_NAME" ]; then
  echo -e "${RED}Usage: ./springfield-runner.sh <feature-name> [--max-iterations N] [--character CHARACTER]${NC}"
  echo -e "${YELLOW}Run with --help for more information${NC}"
  exit 1
fi

# Paths
FEATURE_DIR="$SPRINGFIELD_DIR/$FEATURE_NAME"
PROMPT_FILE="$FEATURE_DIR/PROMPT.md"
PLAN_FILE="$FEATURE_DIR/plan.md"
LEARNINGS_FILE="$FEATURE_DIR/learnings.md"
STATE_FILE="$FEATURE_DIR/state.json"
PROMISES_FILE="$FEATURE_DIR/promises.json"
DONE_FILE="$FEATURE_DIR/DONE"

# Character quotes and roles
declare -A QUOTES
QUOTES[ralph]="I'm helping!"
QUOTES[frink]="GLAVIN! The science is working!"
QUOTES[lisa]="Let me research this further..."
QUOTES[homer]="D'oh! Let me try again..."
QUOTES[bart]="Eat my shorts! Breaking things..."
QUOTES[marge]="Hmmmm... let me organize this properly."
QUOTES[wiggum]="Bake 'em away, toys! Security check..."
QUOTES[smithers]="Excellent choice, sir. Reviewing code..."
QUOTES[barney]="*burp* Can I use this thing?"
QUOTES[cbg]="Worst. Bug. Ever. Verifying..."
QUOTES[troy]="Hi, I'm Troy McClure! Writing docs..."
QUOTES[burns]="Release the hounds! Deploying..."
QUOTES[bob]="Ah, the game is afoot! Investigating..."
QUOTES[maggie]="*suck suck* Building mobile..."
QUOTES[selma]="*sigh* Checking design tokens..."
QUOTES[ned]="Hidilly-ho! Validating UX..."
QUOTES[quimby]="Vote Quimby! Making decisions..."
QUOTES[apu]="Thank you, come again! Running benchmarks..."

declare -A ROLES
ROLES[ralph]="Implementation"
ROLES[frink]="Planning"
ROLES[lisa]="Research"
ROLES[homer]="Skill Builder"
ROLES[bart]="Chaos/Testing"
ROLES[marge]="Prompt Optimizer"
ROLES[wiggum]="Security"
ROLES[smithers]="Code Review"
ROLES[barney]="Usability"
ROLES[cbg]="QA"
ROLES[troy]="Documentation"
ROLES[burns]="Deployment"
ROLES[bob]="Root Cause"
ROLES[maggie]="Mobile"
ROLES[selma]="Design Review"
ROLES[ned]="UX Review"
ROLES[quimby]="Decision"
ROLES[apu]="Performance"

# Initialize feature directory
init_feature() {
  if [ ! -d "$FEATURE_DIR" ]; then
    echo -e "${BLUE}Initializing Springfield feature: $FEATURE_NAME${NC}"
    mkdir -p "$FEATURE_DIR"

    # Create default PROMPT.md
    if [ ! -f "$PROMPT_FILE" ]; then
      cat > "$PROMPT_FILE" << 'EOF'
# Springfield Loop: {FEATURE_NAME}

## Context
Iteration {N} of Springfield loop.

## Your Task
{Describe the task here}

## Success Criteria
1. [ ] {Criterion 1} - `verify command`
2. [ ] {Criterion 2} - `verify command`
3. [ ] {Criterion 3} - Visual/manual verification

## Backpressure (DO NOT skip)
Before outputting <promise>COMPLETE</promise>, verify:
```bash
npm test
npm run build
npm run lint
```

If ANY check fails, fix issues FIRST. Do NOT output COMPLETE with failures.

## Working Files
- Plan: .springfield/{FEATURE_NAME}/plan.md
- Learnings: .springfield/{FEATURE_NAME}/learnings.md
- State: .springfield/{FEATURE_NAME}/state.json

## Rules
1. Fix ALL failing checks before COMPLETE
2. Update plan.md checkboxes as you complete items
3. Append discoveries to learnings.md
4. Small steps - one subtask per iteration max
5. If blocked, output `<promise>BLOCKED:{reason}</promise>`

## Output Format
End your response with exactly ONE of:
- `<promise>COMPLETE</promise>` - All criteria verified passing
- `<promise>ITERATE</promise>` - Made progress, need another pass
- `<promise>BLOCKED:{reason}</promise>` - Cannot proceed

---
BEGIN WORK
EOF
      echo -e "${YELLOW}Created template PROMPT.md - please edit before running${NC}"
      echo -e "${CYAN}Edit: $PROMPT_FILE${NC}"
      exit 0
    fi
  fi

  # Initialize state tracking
  if [ ! -f "$STATE_FILE" ]; then
    cat > "$STATE_FILE" << EOF
{
  "session_id": "$FEATURE_NAME",
  "started": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "current_phase": "$CHARACTER",
  "iteration": 0,
  "path": "UNKNOWN",
  "status": "running",
  "last_update": "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
}
EOF
  fi

  # Initialize promises tracking
  if [ ! -f "$PROMISES_FILE" ]; then
    cat > "$PROMISES_FILE" << EOF
{
  "session": "$FEATURE_NAME",
  "promises": {},
  "mandatory_missing": ["WIGGUM_APPROVED", "SMITHERS_APPROVED", "BARNEY_PASSED", "CBG_APPROVED", "TROY_COMPLETE"]
}
EOF
  fi

  # Initialize learnings
  if [ ! -f "$LEARNINGS_FILE" ]; then
    echo "# Learnings - $FEATURE_NAME" > "$LEARNINGS_FILE"
    echo "" >> "$LEARNINGS_FILE"
    echo "Cross-iteration knowledge. Append findings here." >> "$LEARNINGS_FILE"
    echo "" >> "$LEARNINGS_FILE"
  fi
}

# Update state
update_state() {
  local iter=$1
  local status=$2
  local phase=${3:-$CHARACTER}

  # Use jq if available, otherwise use sed
  if command -v jq &> /dev/null; then
    jq ".iteration = $iter | .status = \"$status\" | .current_phase = \"$phase\" | .last_update = \"$(date -u +%Y-%m-%dT%H:%M:%SZ)\"" \
      "$STATE_FILE" > "$STATE_FILE.tmp" && mv "$STATE_FILE.tmp" "$STATE_FILE"
  else
    # Fallback: recreate the file
    cat > "$STATE_FILE" << EOF
{
  "session_id": "$FEATURE_NAME",
  "started": "$(date -u +%Y-%m-%dT%H:%M:%SZ)",
  "current_phase": "$phase",
  "iteration": $iter,
  "path": "UNKNOWN",
  "status": "$status",
  "last_update": "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
}
EOF
  fi
}

# Record promise
record_promise() {
  local promise=$1
  local timestamp=$(date -u +%Y-%m-%dT%H:%M:%SZ)

  if command -v jq &> /dev/null; then
    jq ".promises.\"$promise\" = {\"status\": \"fulfilled\", \"timestamp\": \"$timestamp\"}" \
      "$PROMISES_FILE" > "$PROMISES_FILE.tmp" && mv "$PROMISES_FILE.tmp" "$PROMISES_FILE"
  fi

  echo -e "${GREEN}✓ Promise fulfilled: $promise${NC}"
}

# Inject iteration number into prompt
prepare_prompt() {
  local iter=$1
  sed "s/{N}/$iter/g; s/{FEATURE_NAME}/$FEATURE_NAME/g" "$PROMPT_FILE"
}

# Check for completion markers in output
check_completion() {
  local output="$1"

  # Check for specific character completion
  if echo "$output" | grep -qE '<promise>[A-Z_]+_COMPLETE</promise>|<promise>[A-Z_]+_APPROVED</promise>|<promise>[A-Z_]+_PASSED</promise>'; then
    local promise=$(echo "$output" | grep -oE '<promise>[A-Z_]+_(COMPLETE|APPROVED|PASSED)</promise>' | head -1 | sed 's/<promise>\(.*\)<\/promise>/\1/')
    record_promise "$promise"
  fi

  # Check for generic COMPLETE
  if echo "$output" | grep -q '<promise>COMPLETE</promise>'; then
    return 0  # Complete
  fi

  # Check for BLOCKED
  if echo "$output" | grep -q '<promise>BLOCKED:'; then
    local reason=$(echo "$output" | grep -o '<promise>BLOCKED:[^<]*</promise>' | sed 's/<promise>BLOCKED:\(.*\)<\/promise>/\1/')
    echo -e "${RED}BLOCKED: $reason${NC}"
    return 2  # Blocked
  fi

  # Check for ITERATE
  if echo "$output" | grep -q '<promise>ITERATE</promise>'; then
    return 1  # Continue iterating
  fi

  # No marker found - continue by default
  return 1
}

# Print banner
print_banner() {
  echo ""
  echo -e "${PURPLE}╔══════════════════════════════════════════════════════════════════════════════╗${NC}"
  echo -e "${PURPLE}║                     🍩 SPRINGFIELD LOOP v6.0                                 ║${NC}"
  echo -e "${PURPLE}║                       Platform Builder Edition                               ║${NC}"
  echo -e "${PURPLE}╠══════════════════════════════════════════════════════════════════════════════╣${NC}"
  echo -e "${PURPLE}║  Feature: ${CYAN}$FEATURE_NAME${PURPLE}$(printf '%*s' $((53 - ${#FEATURE_NAME})) '')║${NC}"
  echo -e "${PURPLE}║  Character: ${YELLOW}${CHARACTER^^}${PURPLE} (${ROLES[$CHARACTER]})$(printf '%*s' $((43 - ${#CHARACTER} - ${#ROLES[$CHARACTER]})) '')║${NC}"
  echo -e "${PURPLE}║  Max Iterations: ${GREEN}$MAX_ITERATIONS${PURPLE}$(printf '%*s' $((47 - ${#MAX_ITERATIONS})) '')║${NC}"
  echo -e "${PURPLE}╠══════════════════════════════════════════════════════════════════════════════╣${NC}"
  echo -e "${PURPLE}║  ${YELLOW}\"${QUOTES[$CHARACTER]}\"${PURPLE}$(printf '%*s' $((61 - ${#QUOTES[$CHARACTER]})) '')║${NC}"
  echo -e "${PURPLE}╚══════════════════════════════════════════════════════════════════════════════╝${NC}"
  echo ""
}

# Main loop
main() {
  init_feature
  print_banner

  # Check if already done
  if [ -f "$DONE_FILE" ]; then
    echo -e "${GREEN}✓ Feature already complete (DONE file exists)${NC}"
    echo -e "${CYAN}To restart, delete: $DONE_FILE${NC}"
    exit 0
  fi

  # Get current iteration from state
  local current_iter=0
  if command -v jq &> /dev/null && [ -f "$STATE_FILE" ]; then
    current_iter=$(jq -r '.iteration // 0' "$STATE_FILE")
  fi

  for ((iter=current_iter+1; iter<=MAX_ITERATIONS; iter++)); do
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}  Iteration $iter of $MAX_ITERATIONS${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

    update_state $iter "running"

    # Prepare prompt with iteration number
    local prompt=$(prepare_prompt $iter)

    # Add learnings context
    if [ -f "$LEARNINGS_FILE" ] && [ -s "$LEARNINGS_FILE" ]; then
      prompt="$prompt

## Previous Learnings
$(cat "$LEARNINGS_FILE")
"
    fi

    # Run Claude with the prompt
    echo -e "${YELLOW}Running Claude...${NC}"
    local output
    output=$(claude -p "$prompt" 2>&1) || true

    # Log output to learnings
    echo "" >> "$LEARNINGS_FILE"
    echo "## Iteration $iter - $(date -u +%Y-%m-%dT%H:%M:%SZ)" >> "$LEARNINGS_FILE"
    echo "\`\`\`" >> "$LEARNINGS_FILE"
    echo "$output" | tail -30 >> "$LEARNINGS_FILE"
    echo "\`\`\`" >> "$LEARNINGS_FILE"

    # Check for completion
    if check_completion "$output"; then
      echo ""
      echo -e "${GREEN}╔══════════════════════════════════════════════════════════════════════════════╗${NC}"
      echo -e "${GREEN}║                          ✅ COMPLETE                                         ║${NC}"
      echo -e "${GREEN}║  Finished after $iter iterations                                              ${NC}"
      echo -e "${GREEN}╚══════════════════════════════════════════════════════════════════════════════╝${NC}"
      touch "$DONE_FILE"
      update_state $iter "complete"
      exit 0
    fi

    local status=$?
    if [ $status -eq 2 ]; then
      # Blocked
      update_state $iter "blocked"
      echo ""
      echo -e "${RED}╔══════════════════════════════════════════════════════════════════════════════╗${NC}"
      echo -e "${RED}║                          ⛔ BLOCKED                                          ║${NC}"
      echo -e "${RED}║  Human intervention required                                                 ║${NC}"
      echo -e "${RED}╚══════════════════════════════════════════════════════════════════════════════╝${NC}"
      exit 2
    fi

    # Continue iterating
    echo -e "${YELLOW}Progress made, continuing...${NC}"
    sleep 2  # Brief pause between iterations
  done

  echo ""
  echo -e "${RED}╔══════════════════════════════════════════════════════════════════════════════╗${NC}"
  echo -e "${RED}║                     ⚠️  MAX ITERATIONS REACHED                               ║${NC}"
  echo -e "${RED}║  Stopped after $MAX_ITERATIONS iterations without completion                          ${NC}"
  echo -e "${RED}║  Review: $LEARNINGS_FILE                                                     ${NC}"
  echo -e "${RED}╚══════════════════════════════════════════════════════════════════════════════╝${NC}"
  update_state $MAX_ITERATIONS "max_iterations"
  exit 1
}

main
