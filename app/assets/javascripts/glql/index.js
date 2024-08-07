import { executeQuery } from './utils/executor';
import { mountPresenter } from './utils/presenter';

const renderGlqlNode = async (el) => {
  el.style.display = 'none';

  const query = el.textContent;
  const { data, config } = await executeQuery(query);

  mountPresenter(el.parentNode, {
    data: (data.project || data.group).issues,
    config,
  });
};

const renderGlqlNodes = async (els) => {
  [...els].forEach(renderGlqlNode);
};

export default renderGlqlNodes;
