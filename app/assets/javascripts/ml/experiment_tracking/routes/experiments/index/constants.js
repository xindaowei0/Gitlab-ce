import { helpPagePath } from '~/helpers/help_page_helper';
import { s__ } from '~/locale';
import { LIST_KEY_CREATED_AT } from '~/ml/model_registry/constants';

export const CREATE_EXPERIMENT_HELP_PATH = helpPagePath(
  'user/project/ml/experiment_tracking/mlflow_client',
  {
    anchor: 'model-experiments',
  },
);

export const MLFLOW_USAGE_MODAL_ID = 'experiment-tracking-mlflow-experiment-usage-model';

export const BASE_SORT_FIELDS = Object.freeze([
  {
    orderBy: 'name',
    label: s__('MlExperimentTracking|Name'),
  },
  {
    orderBy: LIST_KEY_CREATED_AT,
    label: s__('MlExperimentTracking|Created'),
  },
]);
