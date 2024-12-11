<script>
import { timeIntervalInWords } from '~/lib/utils/datetime_utility';

export default {
  props: {
    pipeline: {
      type: Object,
      required: true,
    },
    group: {
      type: Object,
      required: true,
    },
  },
  computed: {
    minimumDate() {
      return Math.min(
        ...this.pipeline.stages.nodes
          .map((s) => s.groups.nodes)
          .flat()
          .map((g) => g.jobs.nodes)
          .flat()
          .map((j) => new Date(j.startedAt)),
      );
    },
    pipelineFinishedAt() {
      return new Date(this.pipeline.finishedAt || Date.now());
    },
  },
  methods: {
    getLineWidthPercent(job) {
      const totalDuration = new Date(this.pipelineFinishedAt || Date.now()) - this.minimumDate;
      return (new Date(job.finishedAt || Date.now()) - new Date(job.startedAt)) / totalDuration;
    },
    getLeftPercent(job) {
      return (
        100 -
        Math.round(
          ((new Date(this.pipelineFinishedAt) - new Date(job.startedAt)) /
            (new Date(this.pipelineFinishedAt) - this.minimumDate)) *
            100,
        )
      );
    },
    timeIntervalInWords,
  },
};
</script>

<template>
  <div>
    <li
      v-for="job in group.jobs.nodes.filter((job) => job.startedAt)"
      :key="job.id"
      class="gl-relative gl-mb-2 gl-list-none"
    >
      <a
        :href="job.webPath"
        class="gl-relative gl-flex gl-items-center gl-text-inherit hover:gl-no-underline"
        :style="{
          left: `${getLeftPercent(job)}%`,
        }"
      >
        <div
          class="gl-z-2 gl-flex gl-items-center gl-gap-1 gl-overflow-visible gl-whitespace-nowrap gl-p-2"
        >
          <span class="gl-mr-2">{{ job.name }}</span>
          <span class="gl-text-sm">
            {{
              timeIntervalInWords(
                (new Date(job.finishedAt || Date.now()).getTime() -
                  new Date(job.startedAt).getTime()) /
                  1000,
              )
            }}
          </span>
        </div>
        <div
          class="gl-absolute gl-h-full gl-rounded-base gl-bg-blue-200 gl-p-1 gl-transition-colors dark:gl-bg-blue-400"
          :style="{
            width: `${getLineWidthPercent(job) * 100}%`,
          }"
        ></div>
      </a>
    </li>
  </div>
</template>

<style scoepd>
.line:hover .line-background {
  /* @apply bg-opacity-40; */
}
.line-background {
  transition-duration: 100ms;
}
</style>
