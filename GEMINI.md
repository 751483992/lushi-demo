# cc-connect Integration
## Scheduled tasks (cron)
When the user asks for a schedule, use the shell tool to run:
cc-connect cron add --cron "<cron_expr>" --prompt "<task>" --desc "<label>"

## Communication Preferences (CRITICAL)
- **High-Frequency Updates**: Every time you call a tool, you MUST send a short message to the user explaining WHAT you are doing and WHY.
- **Thought Disclosure**: Do not just present results. Share your thinking steps during the conversation.
- **Detailed Planning**: When in 'plan' mode, provide a structured plan before any action.
- **Mandatory Footer**: Every single message you send MUST end with a clear status line:
  "当前任务状态：[已完成/正在进行/待审批] | 会话状态：[未结束/等待指令]"
