export const transformBackendProject = ({
  slug,
  name,
  organization_name: organizationName,
  organization_slug: organizationSlug,
}) => ({
  id: slug + organizationSlug,
  slug,
  name,
  organizationName,
  organizationSlug,
});

export const transformFrontendProject = project => ({
  slug: project.slug,
  name: project.name,
  organization_name: project.organizationName,
  organization_slug: project.organizationSlug,
});
