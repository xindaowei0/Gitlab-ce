"use strict";
/// <reference types=".vue-global-types/vue_3.3_false.d.ts" />
var __assign = (this && this.__assign) || function () {
    __assign = Object.assign || function(t) {
        for (var s, i = 1, n = arguments.length; i < n; i++) {
            s = arguments[i];
            for (var p in s) if (Object.prototype.hasOwnProperty.call(s, p))
                t[p] = s[p];
        }
        return t;
    };
    return __assign.apply(this, arguments);
};
var __spreadArray = (this && this.__spreadArray) || function (to, from, pack) {
    if (pack || arguments.length === 2) for (var i = 0, l = from.length, ar; i < l; i++) {
        if (ar || !(i in from)) {
            if (!ar) ar = Array.prototype.slice.call(from, 0, i);
            ar[i] = from[i];
        }
    }
    return to.concat(ar || Array.prototype.slice.call(from));
};
Object.defineProperty(exports, "__esModule", { value: true });
var ui_1 = require("@gitlab/ui");
var immer_1 = require("immer");
var alert_1 = require("~/alert");
var locale_1 = require("~/locale");
var utils_1 = require("~/ci/utils");
var event_hub_1 = require("~/ci/jobs_page/event_hub");
var jobs_table_vue_1 = require("~/ci/jobs_page/components/jobs_table.vue");
var constants_1 = require("~/ci/jobs_page/constants");
var utils_2 = require("../graph/utils");
var constants_2 = require("../graph/constants");
var get_pipeline_jobs_query_graphql_1 = require("./graphql/queries/get_pipeline_jobs.query.graphql");
exports.default = (await Promise.resolve().then(function () { return require('vue'); })).defineComponent({
    name: 'PipelineJobsApp',
    fields: constants_1.JOBS_TAB_FIELDS,
    components: {
        GlIntersectionObserver: ui_1.GlIntersectionObserver,
        GlLoadingIcon: ui_1.GlLoadingIcon,
        GlSkeletonLoader: ui_1.GlSkeletonLoader,
        JobsTable: jobs_table_vue_1.default,
    },
    inject: {
        projectPath: {
            default: '',
        },
        pipelineIid: {
            default: '',
        },
        graphqlResourceEtag: {
            default: '',
        },
    },
    apollo: {
        jobs: {
            context: function () {
                return (0, utils_2.getQueryHeaders)(this.graphqlResourceEtag);
            },
            query: get_pipeline_jobs_query_graphql_1.default,
            pollInterval: constants_2.POLL_INTERVAL,
            variables: function () {
                return __assign({}, this.queryVariables);
            },
            /** @param {import('../../../graphql_shared/types.d.ts').GetPipelineJobsQuery} data */
            update: function (data) {
                var _a, _b, _c;
                console.log(data.project.pipeline.jobs.nodes);
                return ((_c = (_b = (_a = data.project) === null || _a === void 0 ? void 0 : _a.pipeline) === null || _b === void 0 ? void 0 : _b.jobs) === null || _c === void 0 ? void 0 : _c.nodes) || [];
            },
            result: function (_a) {
                var _b, _c, _d;
                var data = _a.data;
                if (!data) {
                    return;
                }
                this.jobsPageInfo = ((_d = (_c = (_b = data.project) === null || _b === void 0 ? void 0 : _b.pipeline) === null || _c === void 0 ? void 0 : _c.jobs) === null || _d === void 0 ? void 0 : _d.pageInfo) || {};
            },
            error: function (error) {
                (0, alert_1.createAlert)({ message: (0, locale_1.__)('An error occurred while fetching the pipelines jobs.') });
                (0, utils_1.reportToSentry)(this.$options.name, error);
            },
        },
    },
    data: function () {
        return {
            jobs: [],
            jobsPageInfo: {},
            firstLoad: true,
        };
    },
    computed: {
        queryVariables: function () {
            return {
                fullPath: this.projectPath,
                iid: this.pipelineIid,
            };
        },
        loading: function () {
            return this.$apollo.queries.jobs.loading;
        },
        showSkeletonLoader: function () {
            return this.firstLoad && this.loading;
        },
        showLoadingSpinner: function () {
            return !this.firstLoad && this.loading;
        },
    },
    mounted: function () {
        event_hub_1.default.$on('jobActionPerformed', this.handleJobAction);
    },
    beforeDestroy: function () {
        event_hub_1.default.$off('jobActionPerformed', this.handleJobAction);
    },
    methods: {
        handleJobAction: function () {
            this.firstLoad = false;
            this.$apollo.queries.jobs.refetch();
        },
        fetchMoreJobs: function () {
            this.firstLoad = false;
            this.$apollo.queries.jobs.fetchMore({
                variables: __assign(__assign({}, this.queryVariables), { after: this.jobsPageInfo.endCursor }),
                updateQuery: function (previousResult, _a) {
                    var fetchMoreResult = _a.fetchMoreResult;
                    var results = (0, immer_1.default)(fetchMoreResult, function (draftData) {
                        draftData.project.pipeline.jobs.nodes = __spreadArray(__spreadArray([], previousResult.project.pipeline.jobs.nodes, true), draftData.project.pipeline.jobs.nodes, true);
                    });
                    return results;
                },
            });
        },
    },
});
;
var __VLS_ctxBase = {};
var __VLS_ctx = __VLS_ctxBase;
var __VLS_localComponents = __assign(__assign(__assign({
    GlIntersectionObserver: ui_1.GlIntersectionObserver,
    GlLoadingIcon: ui_1.GlLoadingIcon,
    GlSkeletonLoader: ui_1.GlSkeletonLoader,
    JobsTable: jobs_table_vue_1.default,
}, {}), {}), __VLS_ctxBase);
var __VLS_components;
var __VLS_styleScopedClasses;
var __VLS_resolvedLocalAndGlobalComponents;
__VLS_elementAsFunction(__VLS_intrinsicElements.div, __VLS_intrinsicElements.div)({});
if (__VLS_ctx.showSkeletonLoader) {
    __VLS_elementAsFunction(__VLS_intrinsicElements.div, __VLS_intrinsicElements.div)(__assign({ class: ("gl-mt-5") }));
    var __VLS_0 = __VLS_resolvedLocalAndGlobalComponents.GlSkeletonLoader;
    /** @type { [typeof __VLS_components.GlSkeletonLoader, typeof __VLS_components.glSkeletonLoader, typeof __VLS_components.GlSkeletonLoader, typeof __VLS_components.glSkeletonLoader, ] } */
    // @ts-ignore
    var __VLS_1 = __VLS_asFunctionalComponent(__VLS_0, new __VLS_0({ width: ((1248)), height: ((73)), }));
    var __VLS_2 = __VLS_1.apply(void 0, __spreadArray([{ width: ((1248)), height: ((73)), }], __VLS_functionalComponentArgsRest(__VLS_1), false));
    __VLS_elementAsFunction(__VLS_intrinsicElements.circle)({ cx: ("748.031"), cy: ("37.7193"), r: ("15.0307"), });
    __VLS_elementAsFunction(__VLS_intrinsicElements.circle)({ cx: ("787.241"), cy: ("37.7193"), r: ("15.0307"), });
    __VLS_elementAsFunction(__VLS_intrinsicElements.circle)({ cx: ("827.759"), cy: ("37.7193"), r: ("15.0307"), });
    __VLS_elementAsFunction(__VLS_intrinsicElements.circle)({ cx: ("866.969"), cy: ("37.7193"), r: ("15.0307"), });
    __VLS_elementAsFunction(__VLS_intrinsicElements.circle)({ cx: ("380"), cy: ("37"), r: ("18"), });
    __VLS_elementAsFunction(__VLS_intrinsicElements.rect)({ x: ("432"), y: ("19"), width: ("126.587"), height: ("15"), });
    __VLS_elementAsFunction(__VLS_intrinsicElements.rect)({ x: ("432"), y: ("41"), width: ("247"), height: ("15"), });
    __VLS_elementAsFunction(__VLS_intrinsicElements.rect)({ x: ("158"), y: ("19"), width: ("86.1"), height: ("15"), });
    __VLS_elementAsFunction(__VLS_intrinsicElements.rect)({ x: ("158"), y: ("41"), width: ("168"), height: ("15"), });
    __VLS_elementAsFunction(__VLS_intrinsicElements.rect)({ x: ("22"), y: ("19"), width: ("96"), height: ("36"), });
    __VLS_elementAsFunction(__VLS_intrinsicElements.rect)({ x: ("924"), y: ("30"), width: ("96"), height: ("15"), });
    __VLS_elementAsFunction(__VLS_intrinsicElements.rect)({ x: ("1057"), y: ("20"), width: ("166"), height: ("35"), });
    __VLS_nonNullable(__VLS_5.slots).default;
    var __VLS_5 = __VLS_pickFunctionalComponentCtx(__VLS_0, __VLS_2);
}
else {
    var __VLS_6 = __VLS_resolvedLocalAndGlobalComponents.JobsTable;
    /** @type { [typeof __VLS_components.JobsTable, typeof __VLS_components.jobsTable, ] } */
    // @ts-ignore
    var __VLS_7 = __VLS_asFunctionalComponent(__VLS_6, new __VLS_6({ jobs: ((__VLS_ctx.jobs)), tableFields: ((__VLS_ctx.$options.fields)), dataTestid: ("jobs-tab-table"), }));
    var __VLS_8 = __VLS_7.apply(void 0, __spreadArray([{ jobs: ((__VLS_ctx.jobs)), tableFields: ((__VLS_ctx.$options.fields)), dataTestid: ("jobs-tab-table"), }], __VLS_functionalComponentArgsRest(__VLS_7), false));
}
if (__VLS_ctx.jobsPageInfo.hasNextPage) {
    var __VLS_12 = __VLS_resolvedLocalAndGlobalComponents.GlIntersectionObserver;
    /** @type { [typeof __VLS_components.GlIntersectionObserver, typeof __VLS_components.glIntersectionObserver, typeof __VLS_components.GlIntersectionObserver, typeof __VLS_components.glIntersectionObserver, ] } */
    // @ts-ignore
    var __VLS_13 = __VLS_asFunctionalComponent(__VLS_12, new __VLS_12(__assign({ 'onAppear': {} })));
    var __VLS_14 = __VLS_13.apply(void 0, __spreadArray([__assign({ 'onAppear': {} })], __VLS_functionalComponentArgsRest(__VLS_13), false));
    var __VLS_18 = void 0;
    var __VLS_19 = {
        onAppear: (__VLS_ctx.fetchMoreJobs)
    };
    var __VLS_15 = void 0;
    var __VLS_16 = void 0;
    if (__VLS_ctx.showLoadingSpinner) {
        var __VLS_20 = __VLS_resolvedLocalAndGlobalComponents.GlLoadingIcon;
        /** @type { [typeof __VLS_components.GlLoadingIcon, typeof __VLS_components.glLoadingIcon, ] } */
        // @ts-ignore
        var __VLS_21 = __VLS_asFunctionalComponent(__VLS_20, new __VLS_20({ size: ("lg"), }));
        var __VLS_22 = __VLS_21.apply(void 0, __spreadArray([{ size: ("lg"), }], __VLS_functionalComponentArgsRest(__VLS_21), false));
    }
    __VLS_nonNullable(__VLS_17.slots).default;
    var __VLS_17 = __VLS_pickFunctionalComponentCtx(__VLS_12, __VLS_14);
}
__VLS_styleScopedClasses['gl-mt-5'];
var __VLS_slots;
var __VLS_inheritedAttrs;
var __VLS_refs = {};
var __VLS_templateResult = { slots: __VLS_slots,
    refs: $refs,
    attrs: {},
};
var __VLS_internalComponent;
