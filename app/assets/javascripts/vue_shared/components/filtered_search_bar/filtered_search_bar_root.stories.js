import FilteredSearchBarRoot from './filtered_search_bar_root.vue';

export default {
  component: FilteredSearchBarRoot,
  title: 'vue_shared/components/filtered_search_bar/filtered_search_bar_root',
};

const Template = (args, { argTypes }) => ({
  components: { FilteredSearchBarRoot },

  props: Object.keys(argTypes),
  template: '<FilteredSearchBarRoot v-bind="$props" />',
});

export const Default = Template.bind({});
Default.args = {
  namespace: 'explore',
  recentSearchesStorageKey: 'projects',
  tokens: [
    {
      type: 'language',
      icon: 'lock',
      title: 'Language',
      token: {
        name: 'GlFilteredSearchToken',
        __v_skip: true,
        components: {
          GlToken: {
            name: 'GlToken',
            components: {
              CloseButton: {
                name: 'CloseButton',
                components: {
                  GlButton: {
                    name: 'GlButton',
                    components: {
                      GlIcon: {
                        name: 'GlIcon',
                        props: {
                          ariaLabel: {
                            required: false,
                          },
                          name: {
                            required: true,
                          },
                          size: {
                            required: false,
                            default: 16,
                          },
                          variant: {
                            required: false,
                            default: 'current',
                          },
                        },
                        computed: {},
                        staticRenderFns: [],
                        _compiled: true,
                        _Ctor: {},
                        components: {},
                        directives: {},
                        filters: {},
                        methods: {},
                        beforeCreate: [null, null, null, null],
                        serverPrefetch: [null],
                        created: [null],
                        destroyed: [null],
                      },
                      GlLoadingIcon: {
                        name: 'GlLoadingIcon',
                        props: {
                          label: {
                            required: false,
                            default: 'Loading',
                          },
                          size: {
                            required: false,
                            default: 'sm',
                          },
                          color: {
                            required: false,
                            default: 'dark',
                          },
                          variant: {
                            required: false,
                            default: 'spinner',
                          },
                          inline: {
                            required: false,
                            default: false,
                          },
                        },
                        computed: {},
                        staticRenderFns: [],
                        _compiled: true,
                      },
                    },
                    mixins: [
                      {
                        directives: {
                          SafeLink: {},
                        },
                        props: {
                          isUnsafeLink: {
                            required: false,
                            default: false,
                          },
                          target: {
                            required: false,
                            default: null,
                          },
                        },
                        computed: {},
                      },
                    ],
                    props: {
                      isUnsafeLink: {
                        required: false,
                        default: false,
                      },
                      target: {
                        required: false,
                        default: null,
                      },
                      category: {
                        required: false,
                        default: 'primary',
                      },
                      variant: {
                        required: false,
                        default: 'default',
                      },
                      size: {
                        required: false,
                        default: 'medium',
                      },
                      selected: {
                        required: false,
                        default: false,
                      },
                      icon: {
                        required: false,
                        default: '',
                      },
                      label: {
                        required: false,
                        default: false,
                      },
                      loading: {
                        required: false,
                        default: false,
                      },
                      buttonTextClasses: {
                        required: false,
                        default: '',
                      },
                      block: {
                        required: false,
                        default: false,
                      },
                      disabled: {
                        required: false,
                        default: false,
                      },
                    },
                    computed: {},
                    mounted: [null],
                    staticRenderFns: [],
                    _compiled: true,
                    _Ctor: {},
                    directives: {},
                    filters: {},
                    methods: {},
                    beforeCreate: [null, null, null, null],
                    serverPrefetch: [null],
                    created: [null],
                    destroyed: [null],
                  },
                },
                props: {
                  label: {
                    required: false,
                  },
                },
                staticRenderFns: [],
                _compiled: true,
              },
            },
            props: {
              viewOnly: {
                required: false,
                default: false,
              },
              variant: {
                required: false,
                default: 'default',
              },
              removeLabel: {
                required: false,
              },
            },
            computed: {},
            methods: {},
            staticRenderFns: [],
            _compiled: true,
          },
          GlFilteredSearchTokenSegment: {
            name: 'GlFilteredSearchTokenSegment',
            components: {
              GlFilteredSearchSuggestionList: {
                name: 'GlFilteredSearchSuggestionList',
                inject: ['suggestionsListClass', 'termsAsTokens'],
                props: {
                  initialValue: {
                    required: false,
                    default: null,
                  },
                },
                computed: {},
                watch: {},
                methods: {},
                staticRenderFns: [],
                _compiled: true,
              },
              GlFilteredSearchSuggestion: {
                name: 'GlFilteredSearchSuggestion',
                components: {
                  GlDropdownItem: {
                    name: 'GlDropdownItem',
                    components: {
                      GlIcon: {
                        name: 'GlIcon',
                        props: {
                          ariaLabel: {
                            required: false,
                          },
                          name: {
                            required: true,
                          },
                          size: {
                            required: false,
                            default: 16,
                          },
                          variant: {
                            required: false,
                            default: 'current',
                          },
                        },
                        computed: {},
                        staticRenderFns: [],
                        _compiled: true,
                        _Ctor: {},
                        components: {},
                        directives: {},
                        filters: {},
                        methods: {},
                        beforeCreate: [null, null, null, null],
                        serverPrefetch: [null],
                        created: [null],
                        destroyed: [null],
                      },
                      GlAvatar: {
                        name: 'GlAvatar',
                        props: {
                          entityId: {
                            required: false,
                            default: 0,
                          },
                          entityName: {
                            required: false,
                            default: '',
                          },
                          src: {
                            required: false,
                            default: '',
                          },
                          fallbackOnError: {
                            required: false,
                            default: false,
                          },
                          alt: {
                            required: false,
                            default: 'avatar',
                          },
                          size: {
                            type: [null, null],
                            required: false,
                            default: 64,
                          },
                          shape: {
                            required: false,
                            default: 'circle',
                          },
                        },
                        computed: {},
                        watch: {},
                        methods: {},
                        staticRenderFns: [],
                        _compiled: true,
                        _Ctor: {},
                      },
                      GlButton: {
                        name: 'GlButton',
                        components: {
                          GlIcon: {
                            name: 'GlIcon',
                            props: {
                              ariaLabel: {
                                required: false,
                              },
                              name: {
                                required: true,
                              },
                              size: {
                                required: false,
                                default: 16,
                              },
                              variant: {
                                required: false,
                                default: 'current',
                              },
                            },
                            computed: {},
                            staticRenderFns: [],
                            _compiled: true,
                            _Ctor: {},
                            components: {},
                            directives: {},
                            filters: {},
                            methods: {},
                            beforeCreate: [null, null, null, null],
                            serverPrefetch: [null],
                            created: [null],
                            destroyed: [null],
                          },
                          GlLoadingIcon: {
                            name: 'GlLoadingIcon',
                            props: {
                              label: {
                                required: false,
                                default: 'Loading',
                              },
                              size: {
                                required: false,
                                default: 'sm',
                              },
                              color: {
                                required: false,
                                default: 'dark',
                              },
                              variant: {
                                required: false,
                                default: 'spinner',
                              },
                              inline: {
                                required: false,
                                default: false,
                              },
                            },
                            computed: {},
                            staticRenderFns: [],
                            _compiled: true,
                          },
                        },
                        mixins: [
                          {
                            directives: {
                              SafeLink: {},
                            },
                            props: {
                              isUnsafeLink: {
                                required: false,
                                default: false,
                              },
                              target: {
                                required: false,
                                default: null,
                              },
                            },
                            computed: {},
                          },
                        ],
                        props: {
                          isUnsafeLink: {
                            required: false,
                            default: false,
                          },
                          target: {
                            required: false,
                            default: null,
                          },
                          category: {
                            required: false,
                            default: 'primary',
                          },
                          variant: {
                            required: false,
                            default: 'default',
                          },
                          size: {
                            required: false,
                            default: 'medium',
                          },
                          selected: {
                            required: false,
                            default: false,
                          },
                          icon: {
                            required: false,
                            default: '',
                          },
                          label: {
                            required: false,
                            default: false,
                          },
                          loading: {
                            required: false,
                            default: false,
                          },
                          buttonTextClasses: {
                            required: false,
                            default: '',
                          },
                          block: {
                            required: false,
                            default: false,
                          },
                          disabled: {
                            required: false,
                            default: false,
                          },
                        },
                        computed: {},
                        mounted: [null],
                        staticRenderFns: [],
                        _compiled: true,
                        _Ctor: {},
                        directives: {},
                        filters: {},
                        methods: {},
                        beforeCreate: [null, null, null, null],
                        serverPrefetch: [null],
                        created: [null],
                        destroyed: [null],
                      },
                    },
                    inheritAttrs: false,
                    props: {
                      avatarUrl: {
                        required: false,
                        default: '',
                      },
                      iconColor: {
                        required: false,
                        default: '',
                      },
                      iconName: {
                        required: false,
                        default: '',
                      },
                      iconRightAriaLabel: {
                        required: false,
                        default: '',
                      },
                      iconRightName: {
                        required: false,
                        default: '',
                      },
                      isChecked: {
                        required: false,
                        default: false,
                      },
                      isCheckItem: {
                        required: false,
                        default: false,
                      },
                      isCheckCentered: {
                        required: false,
                        default: false,
                      },
                      secondaryText: {
                        required: false,
                        default: '',
                      },
                    },
                    computed: {},
                    methods: {},
                    staticRenderFns: [],
                    _compiled: true,
                  },
                },
                inject: ['filteredSearchSuggestionListInstance'],
                inheritAttrs: false,
                props: {
                  value: {
                    required: true,
                  },
                },
                computed: {},
                watch: {},
                methods: {},
                staticRenderFns: [],
                _compiled: true,
              },
            },
            inject: {
              portalName: {
                from: 'portalName',
              },
              alignSuggestions: {
                from: 'alignSuggestions',
              },
              termsAsTokens: {
                from: 'termsAsTokens',
              },
            },
            inheritAttrs: false,
            props: {
              active: {
                required: false,
                default: false,
              },
              isTerm: {
                required: false,
                default: false,
              },
              label: {
                required: false,
                default: 'Search',
              },
              multiSelect: {
                required: false,
                default: false,
              },
              options: {
                required: false,
              },
              optionTextField: {
                required: false,
                default: 'title',
              },
              customInputKeydownHandler: {
                required: false,
              },
              value: {
                required: true,
              },
              searchInputAttributes: {
                required: false,
              },
              isLastToken: {
                required: false,
                default: false,
              },
              currentValue: {
                required: false,
              },
              cursorPosition: {
                required: false,
                default: 'end',
              },
              viewOnly: {
                required: false,
                default: false,
              },
            },
            computed: {
              inputValue: {},
            },
            watch: {
              active: {
                immediate: true,
                user: true,
              },
            },
            methods: {},
            staticRenderFns: [],
            _compiled: true,
            _Ctor: {},
          },
        },
        inheritAttrs: false,
        props: {
          availableTokens: {
            required: false,
          },
          config: {
            required: false,
          },
          active: {
            required: false,
            default: false,
          },
          multiSelectValues: {
            required: false,
          },
          value: {
            required: false,
          },
          showFriendlyText: {
            required: false,
            default: false,
          },
          cursorPosition: {
            required: false,
            default: 'end',
          },
          viewOnly: {
            required: false,
            default: false,
          },
          dataSegmentInputAttributes: {
            required: false,
          },
        },
        computed: {},
        segments: {
          SEGMENT_TITLE: 'TYPE',
          SEGMENT_DATA: 'DATA',
          SEGMENT_OPERATOR: 'OPERATOR',
        },
        watch: {
          tokenValue: {
            deep: true,
          },
          value: {},
          active: {
            immediate: true,
          },
        },
        methods: {},
        staticRenderFns: [],
        _compiled: true,
      },
      unique: true,
      operators: [
        {
          value: '=',
          description: 'is',
        },
      ],
      options: [],
    },
    {
      type: 'min_access_level',
      icon: 'user',
      title: 'Role',
      token: {
        name: 'GlFilteredSearchToken',
        __v_skip: true,
        components: {
          GlToken: {
            name: 'GlToken',
            components: {
              CloseButton: {
                name: 'CloseButton',
                components: {
                  GlButton: {
                    name: 'GlButton',
                    components: {
                      GlIcon: {
                        name: 'GlIcon',
                        props: {
                          ariaLabel: {
                            required: false,
                          },
                          name: {
                            required: true,
                          },
                          size: {
                            required: false,
                            default: 16,
                          },
                          variant: {
                            required: false,
                            default: 'current',
                          },
                        },
                        computed: {},
                        staticRenderFns: [],
                        _compiled: true,
                        _Ctor: {},
                        components: {},
                        directives: {},
                        filters: {},
                        methods: {},
                        beforeCreate: [null, null, null, null],
                        serverPrefetch: [null],
                        created: [null],
                        destroyed: [null],
                      },
                      GlLoadingIcon: {
                        name: 'GlLoadingIcon',
                        props: {
                          label: {
                            required: false,
                            default: 'Loading',
                          },
                          size: {
                            required: false,
                            default: 'sm',
                          },
                          color: {
                            required: false,
                            default: 'dark',
                          },
                          variant: {
                            required: false,
                            default: 'spinner',
                          },
                          inline: {
                            required: false,
                            default: false,
                          },
                        },
                        computed: {},
                        staticRenderFns: [],
                        _compiled: true,
                      },
                    },
                    mixins: [
                      {
                        directives: {
                          SafeLink: {},
                        },
                        props: {
                          isUnsafeLink: {
                            required: false,
                            default: false,
                          },
                          target: {
                            required: false,
                            default: null,
                          },
                        },
                        computed: {},
                      },
                    ],
                    props: {
                      isUnsafeLink: {
                        required: false,
                        default: false,
                      },
                      target: {
                        required: false,
                        default: null,
                      },
                      category: {
                        required: false,
                        default: 'primary',
                      },
                      variant: {
                        required: false,
                        default: 'default',
                      },
                      size: {
                        required: false,
                        default: 'medium',
                      },
                      selected: {
                        required: false,
                        default: false,
                      },
                      icon: {
                        required: false,
                        default: '',
                      },
                      label: {
                        required: false,
                        default: false,
                      },
                      loading: {
                        required: false,
                        default: false,
                      },
                      buttonTextClasses: {
                        required: false,
                        default: '',
                      },
                      block: {
                        required: false,
                        default: false,
                      },
                      disabled: {
                        required: false,
                        default: false,
                      },
                    },
                    computed: {},
                    mounted: [null],
                    staticRenderFns: [],
                    _compiled: true,
                    _Ctor: {},
                    directives: {},
                    filters: {},
                    methods: {},
                    beforeCreate: [null, null, null, null],
                    serverPrefetch: [null],
                    created: [null],
                    destroyed: [null],
                  },
                },
                props: {
                  label: {
                    required: false,
                  },
                },
                staticRenderFns: [],
                _compiled: true,
              },
            },
            props: {
              viewOnly: {
                required: false,
                default: false,
              },
              variant: {
                required: false,
                default: 'default',
              },
              removeLabel: {
                required: false,
              },
            },
            computed: {},
            methods: {},
            staticRenderFns: [],
            _compiled: true,
          },
          GlFilteredSearchTokenSegment: {
            name: 'GlFilteredSearchTokenSegment',
            components: {
              GlFilteredSearchSuggestionList: {
                name: 'GlFilteredSearchSuggestionList',
                inject: ['suggestionsListClass', 'termsAsTokens'],
                props: {
                  initialValue: {
                    required: false,
                    default: null,
                  },
                },
                computed: {},
                watch: {},
                methods: {},
                staticRenderFns: [],
                _compiled: true,
              },
              GlFilteredSearchSuggestion: {
                name: 'GlFilteredSearchSuggestion',
                components: {
                  GlDropdownItem: {
                    name: 'GlDropdownItem',
                    components: {
                      GlIcon: {
                        name: 'GlIcon',
                        props: {
                          ariaLabel: {
                            required: false,
                          },
                          name: {
                            required: true,
                          },
                          size: {
                            required: false,
                            default: 16,
                          },
                          variant: {
                            required: false,
                            default: 'current',
                          },
                        },
                        computed: {},
                        staticRenderFns: [],
                        _compiled: true,
                        _Ctor: {},
                        components: {},
                        directives: {},
                        filters: {},
                        methods: {},
                        beforeCreate: [null, null, null, null],
                        serverPrefetch: [null],
                        created: [null],
                        destroyed: [null],
                      },
                      GlAvatar: {
                        name: 'GlAvatar',
                        props: {
                          entityId: {
                            required: false,
                            default: 0,
                          },
                          entityName: {
                            required: false,
                            default: '',
                          },
                          src: {
                            required: false,
                            default: '',
                          },
                          fallbackOnError: {
                            required: false,
                            default: false,
                          },
                          alt: {
                            required: false,
                            default: 'avatar',
                          },
                          size: {
                            type: [null, null],
                            required: false,
                            default: 64,
                          },
                          shape: {
                            required: false,
                            default: 'circle',
                          },
                        },
                        computed: {},
                        watch: {},
                        methods: {},
                        staticRenderFns: [],
                        _compiled: true,
                        _Ctor: {},
                      },
                      GlButton: {
                        name: 'GlButton',
                        components: {
                          GlIcon: {
                            name: 'GlIcon',
                            props: {
                              ariaLabel: {
                                required: false,
                              },
                              name: {
                                required: true,
                              },
                              size: {
                                required: false,
                                default: 16,
                              },
                              variant: {
                                required: false,
                                default: 'current',
                              },
                            },
                            computed: {},
                            staticRenderFns: [],
                            _compiled: true,
                            _Ctor: {},
                            components: {},
                            directives: {},
                            filters: {},
                            methods: {},
                            beforeCreate: [null, null, null, null],
                            serverPrefetch: [null],
                            created: [null],
                            destroyed: [null],
                          },
                          GlLoadingIcon: {
                            name: 'GlLoadingIcon',
                            props: {
                              label: {
                                required: false,
                                default: 'Loading',
                              },
                              size: {
                                required: false,
                                default: 'sm',
                              },
                              color: {
                                required: false,
                                default: 'dark',
                              },
                              variant: {
                                required: false,
                                default: 'spinner',
                              },
                              inline: {
                                required: false,
                                default: false,
                              },
                            },
                            computed: {},
                            staticRenderFns: [],
                            _compiled: true,
                          },
                        },
                        mixins: [
                          {
                            directives: {
                              SafeLink: {},
                            },
                            props: {
                              isUnsafeLink: {
                                required: false,
                                default: false,
                              },
                              target: {
                                required: false,
                                default: null,
                              },
                            },
                            computed: {},
                          },
                        ],
                        props: {
                          isUnsafeLink: {
                            required: false,
                            default: false,
                          },
                          target: {
                            required: false,
                            default: null,
                          },
                          category: {
                            required: false,
                            default: 'primary',
                          },
                          variant: {
                            required: false,
                            default: 'default',
                          },
                          size: {
                            required: false,
                            default: 'medium',
                          },
                          selected: {
                            required: false,
                            default: false,
                          },
                          icon: {
                            required: false,
                            default: '',
                          },
                          label: {
                            required: false,
                            default: false,
                          },
                          loading: {
                            required: false,
                            default: false,
                          },
                          buttonTextClasses: {
                            required: false,
                            default: '',
                          },
                          block: {
                            required: false,
                            default: false,
                          },
                          disabled: {
                            required: false,
                            default: false,
                          },
                        },
                        computed: {},
                        mounted: [null],
                        staticRenderFns: [],
                        _compiled: true,
                        _Ctor: {},
                        directives: {},
                        filters: {},
                        methods: {},
                        beforeCreate: [null, null, null, null],
                        serverPrefetch: [null],
                        created: [null],
                        destroyed: [null],
                      },
                    },
                    inheritAttrs: false,
                    props: {
                      avatarUrl: {
                        required: false,
                        default: '',
                      },
                      iconColor: {
                        required: false,
                        default: '',
                      },
                      iconName: {
                        required: false,
                        default: '',
                      },
                      iconRightAriaLabel: {
                        required: false,
                        default: '',
                      },
                      iconRightName: {
                        required: false,
                        default: '',
                      },
                      isChecked: {
                        required: false,
                        default: false,
                      },
                      isCheckItem: {
                        required: false,
                        default: false,
                      },
                      isCheckCentered: {
                        required: false,
                        default: false,
                      },
                      secondaryText: {
                        required: false,
                        default: '',
                      },
                    },
                    computed: {},
                    methods: {},
                    staticRenderFns: [],
                    _compiled: true,
                  },
                },
                inject: ['filteredSearchSuggestionListInstance'],
                inheritAttrs: false,
                props: {
                  value: {
                    required: true,
                  },
                },
                computed: {},
                watch: {},
                methods: {},
                staticRenderFns: [],
                _compiled: true,
              },
            },
            inject: {
              portalName: {
                from: 'portalName',
              },
              alignSuggestions: {
                from: 'alignSuggestions',
              },
              termsAsTokens: {
                from: 'termsAsTokens',
              },
            },
            inheritAttrs: false,
            props: {
              active: {
                required: false,
                default: false,
              },
              isTerm: {
                required: false,
                default: false,
              },
              label: {
                required: false,
                default: 'Search',
              },
              multiSelect: {
                required: false,
                default: false,
              },
              options: {
                required: false,
              },
              optionTextField: {
                required: false,
                default: 'title',
              },
              customInputKeydownHandler: {
                required: false,
              },
              value: {
                required: true,
              },
              searchInputAttributes: {
                required: false,
              },
              isLastToken: {
                required: false,
                default: false,
              },
              currentValue: {
                required: false,
              },
              cursorPosition: {
                required: false,
                default: 'end',
              },
              viewOnly: {
                required: false,
                default: false,
              },
            },
            computed: {
              inputValue: {},
            },
            watch: {
              active: {
                immediate: true,
                user: true,
              },
            },
            methods: {},
            staticRenderFns: [],
            _compiled: true,
            _Ctor: {},
          },
        },
        inheritAttrs: false,
        props: {
          availableTokens: {
            required: false,
          },
          config: {
            required: false,
          },
          active: {
            required: false,
            default: false,
          },
          multiSelectValues: {
            required: false,
          },
          value: {
            required: false,
          },
          showFriendlyText: {
            required: false,
            default: false,
          },
          cursorPosition: {
            required: false,
            default: 'end',
          },
          viewOnly: {
            required: false,
            default: false,
          },
          dataSegmentInputAttributes: {
            required: false,
          },
        },
        computed: {},
        segments: {
          SEGMENT_TITLE: 'TYPE',
          SEGMENT_DATA: 'DATA',
          SEGMENT_OPERATOR: 'OPERATOR',
        },
        watch: {
          tokenValue: {
            deep: true,
          },
          value: {},
          active: {
            immediate: true,
          },
        },
        methods: {},
        staticRenderFns: [],
        _compiled: true,
      },
      unique: true,
      operators: [
        {
          value: '=',
          description: 'is',
        },
      ],
      options: [
        {
          value: '50',
          title: 'Owner',
        },
      ],
    },
  ],
  sortOptions: [],
  initialFilterValue: [
    {
      type: 'filtered-search-term',
      value: {
        data: '',
      },
    },
  ],
  initialSortBy: '',
  showCheckbox: false,
  checkboxChecked: false,
  searchInputPlaceholder: 'Search or filter results…',
  suggestionsListClass: '',
  searchButtonAttributes: {},
  searchInputAttributes: {},
  showFriendlyText: false,
  syncFilterAndSort: true,
  termsAsTokens: true,
  searchTextOptionLabel: 'Search for this text',
  showSearchButton: true,
};
