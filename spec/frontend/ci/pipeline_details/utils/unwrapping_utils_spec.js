import {
  unwrapGroups,
  unwrapNodesWithName,
  unwrapJobWithNeeds,
} from '~/ci/pipeline_details/utils/unwrapping_utils';

const groupsArray = [
  {
    name: 'build_a',
    size: 1,
    status: {
      label: 'passed',
      group: 'success',
      icon: 'status_success',
    },
  },
  {
    name: 'bob_the_build',
    size: 1,
    status: {
      label: 'passed',
      group: 'success',
      icon: 'status_success',
    },
  },
];

const basicStageInfo = {
  name: 'center_stage',
  status: {
    action: null,
  },
};

const stagesAndGroups = [
  {
    ...basicStageInfo,
    groups: {
      nodes: groupsArray,
    },
  },
];

const needArray = [
  {
    name: 'build_b',
  },
];

const elephantArray = [
  {
    name: 'build_b',
    elephant: 'gray',
  },
];

const baseJobs = {
  name: 'test_d',
  status: {
    icon: 'status_success',
    tooltip: null,
    hasDetails: true,
    detailsPath: '/root/abcd-dag/-/pipelines/162',
    group: 'success',
    action: null,
  },
};

const jobArrayWithNeeds = [
  {
    ...baseJobs,
    needs: {
      nodes: needArray,
    },
  },
];

const jobArrayWithElephant = [
  {
    ...baseJobs,
    needs: {
      nodes: elephantArray,
    },
  },
];

describe('Shared pipeline unwrapping utils', () => {
  describe('unwrapGroups', () => {
    it('takes stages without nodes and returns the unwrapped groups', () => {
      expect(unwrapGroups(stagesAndGroups)[0].node.groups).toEqual(groupsArray);
    });

    it('keeps other stage properties intact', () => {
      expect(unwrapGroups(stagesAndGroups)[0].node).toMatchObject(basicStageInfo);
    });
  });

  describe('unwrapNodesWithName', () => {
    it('works with no field argument', () => {
      expect(unwrapNodesWithName(jobArrayWithNeeds, 'needs')[0].needs).toEqual([needArray[0].name]);
    });

    it('works with custom field argument', () => {
      expect(unwrapNodesWithName(jobArrayWithElephant, 'needs', 'elephant')[0].needs).toEqual([
        elephantArray[0].elephant,
      ]);
    });
  });

  describe('unwrapJobWithNeeds', () => {
    describe('PREVIOUS_STAGE_JOBS_UNION_NEEDS_PROPERTY addition', () => {
      it('correctly adds PREVIOUS_STAGE_JOBS_UNION_NEEDS_PROPERTY to each job', () => {
        const jobArray = [
          {
            name: 'job_a',
            previousStageJobs: { nodes: [{ name: 'dep_a' }] },
            needs: { nodes: [{ name: 'dep_b' }] },
          },
          {
            name: 'job_b',
            previousStageJobs: { nodes: [{ name: 'dep_c' }] },
            needs: { nodes: [] },
          },
        ];

        const result = unwrapJobWithNeeds(jobArray);

        expect(result).toHaveLength(2);
        expect(result[0]).toHaveProperty('previousStageJobsUnionNeeds');
        expect(result[1]).toHaveProperty('previousStageJobsUnionNeeds');
        expect(result[0].previousStageJobs).toEqual(['dep_a']);
        expect(result[0].needs).toEqual(['dep_b']);
        expect(result[0].previousStageJobsUnionNeeds).toEqual(['dep_a', 'dep_b']);
        expect(result[1].previousStageJobs).toEqual(['dep_c']);
        expect(result[1].needs).toEqual([]);
        expect(result[1].previousStageJobsUnionNeeds).toEqual(['dep_c']);
      });
    });

    describe('data integrity through unwrapping process', () => {
      it('preserves original job properties', () => {
        const originalJob = {
          name: 'complex_job',
          id: '123',
          status: { icon: 'status_success', label: 'passed' },
          kind: 'BUILD',
          customProperty: 'should_be_preserved',
          previousStageJobs: { nodes: [{ name: 'stage_dep' }] },
          needs: { nodes: [{ name: 'explicit_dep' }] },
        };

        const result = unwrapJobWithNeeds([originalJob]);

        expect(result[0].name).toBe('complex_job');
        expect(result[0].id).toBe('123');
        expect(result[0].status).toEqual({ icon: 'status_success', label: 'passed' });
        expect(result[0].kind).toBe('BUILD');
        expect(result[0].customProperty).toBe('should_be_preserved');
      });

      it('maintains job order', () => {
        const jobArray = [
          { name: 'first_job', previousStageJobs: { nodes: [] }, needs: { nodes: [] } },
          { name: 'second_job', previousStageJobs: { nodes: [] }, needs: { nodes: [] } },
          { name: 'third_job', previousStageJobs: { nodes: [] }, needs: { nodes: [] } },
        ];

        const result = unwrapJobWithNeeds(jobArray);

        expect(result).toHaveLength(3);
        expect(result[0].name).toBe('first_job');
        expect(result[1].name).toBe('second_job');
        expect(result[2].name).toBe('third_job');
      });
    });
  });
});
