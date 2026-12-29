import type { Register } from 'claude-code'

// Solarized Dark - Vivid (matches the Ghostty theme)
const BAR = '#073642'    // base02: a navy a step above the background
const TEXT = '#c5d1d1'   // light base1, easy to read on navy
const ARROW = '#529ef9'  // vivid blue

export const register: Register = on => {
  // Your own typed prompts: draw them on a navy bar.
  on('ui.render', { component: 'UserMessage' }, ($, e, next) => {
    if (e.surface !== 'terminal' || e.props.origin.kind !== 'composer') {
      return next(e)
    }
    const { Box, Text } = $.ui.resolve(e)

    return (
      <Box backgroundColor={BAR} paddingX={1} width="100%">
        <Text color={ARROW} bold>{'❯ '}</Text>
        <Text color={TEXT} backgroundColor={BAR}>{e.props.text}</Text>
      </Box>
    )
  })
}
