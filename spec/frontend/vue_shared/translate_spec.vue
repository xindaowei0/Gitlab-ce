<template>
  <div>
    <span id="singular">
      {{ __('singular') }}
    </span>
    <span id="plural">
      {{ n__('plural', 'plurals', 2) }}
    </span>
    <div>
      <span id="plural-sub-01">
        {{ n__('%d day', '%d days', 1) }}
      </span>
      <span id="plural-sub-02">
        {{ n__('%d day', '%d days', 2) }}
      </span>
    </div>
    <div>
      <span id="context-two">
        {{ s__('Context', 'Foobar') }}
      </span>
      <span id="context-pipe">
        {{ s__('Context|Foobar') }}
      </span>
    </div>
    <span id="multiline-singular">
      {{
        __(`
            multiline
            string
            `)
      }}
    </span>
    <span id="multiline-plural">
      {{
        n__(
          `
            multiline
            string
            `,
          `
            multiline
            strings
            `,
          2,
        )
      }}
    </span>
    <span id="multiline-context">
      {{
        s__(
          `
            Context|
            multiline
            string
            `,
        )
      }}
    </span>
  </div>
</template>
