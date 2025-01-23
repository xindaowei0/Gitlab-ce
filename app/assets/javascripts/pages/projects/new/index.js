import {
  initNewProjectForm,
  initNewProjectCreation,
  initNewProjectUrlSelect,
  initDeploymentTargetSelect,
} from '~/projects/new';
import initProjectVisibilitySelector from '~/projects/project_visibility';

initNewProjectForm();
initProjectVisibilitySelector();
initNewProjectCreation();
initNewProjectUrlSelect();
initDeploymentTargetSelect();
